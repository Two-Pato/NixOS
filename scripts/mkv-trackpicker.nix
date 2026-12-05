{ pkgs }:

pkgs.writeShellApplication {
  name = "mkv-trackpicker";

  runtimeInputs = with pkgs; [
    mkvtoolnix-cli
    coreutils
    gnused
    jq
    util-linux
  ];

  text = ''
    usage() {
      cat <<'EOF'
    Usage: mkv-trackpicker [-n] [-f] [DIR]

      Interactively choose which audio/subtitle tracks to keep for every
      .mkv in DIR (default: current directory). Output goes to DIR/remuxed/.

      -n   dry run: print the mkvmerge commands, do not run them
      -f   overwrite existing files in remuxed/ (default: skip them)
      -h   show this help

    At each prompt you can enter track IDs (1,2), language codes (jpn,eng),
    a mix of both (jpn,3), Enter for all, or "none" to remove all.
    Language codes are matched per file, so they keep working across files
    whose track IDs differ.
    EOF
    }

    dry_run=0
    force=0
    while getopts "nfh" opt; do
      case "$opt" in
        n) dry_run=1 ;;
        f) force=1 ;;
        h) usage; exit 0 ;;
        *) usage; exit 2 ;;
      esac
    done
    shift $((OPTIND - 1))

    tmp=""
    trap 'rm -f "''${tmp:-}"; echo; echo "Aborted."; exit 130' INT

    cd "''${1:-.}"
    outdir="remuxed"
    if [ "$dry_run" -eq 0 ]; then
      mkdir -p "$outdir"
    fi

    shopt -s nullglob nocaseglob
    files=(./*.mkv)
    if [ "''${#files[@]}" -eq 0 ]; then
      echo "No .mkv files found."
      exit 1
    fi

    # ---------------------------------------------------------------- helpers

    join_csv() { local IFS=,; printf '%s' "$*"; }

    count_type() { # type json
      jq -r --arg t "$1" '[.tracks[] | select(.type == $t)] | length' <<<"$2"
    }

    show_tracks() { # json
      local out
      out="$(jq -r '
        (["ID", "Type", "Lang", "Codec", "Name", "Default"] | @tsv),
        (.tracks[] | [
          .id,
          .type,
          (.properties.language // "und"),
          .codec,
          (.properties.track_name | if . == null or . == "" then "-" else . end),
          (if .properties.default_track then "default" else "-" end)
        ] | @tsv)' <<<"$1" | column -t -s $'\t' | sed 's/^/  /')"

      if [ -t 1 ]; then
        printf '\033[1m%s\033[0m\n' "$(sed -n 1p <<<"$out")"
        sed 1d <<<"$out"
      else
        echo "$out"
      fi
    }

    # resolve TYPE SPEC JSON -> fills RESOLVED (array of track IDs, may be empty)
    # SPEC is "all", "none", or comma-separated IDs / language codes.
    # Returns 1 (with a message) if the spec doesn't fit this file.
    resolve() {
      local type="$1" spec="$2" json="$3" tok
      local -a toks m
      RESOLVED=()

      case "$spec" in
        all)
          mapfile -t RESOLVED < <(jq -r --arg t "$type" \
            '.tracks[] | select(.type == $t) | .id' <<<"$json")
          return 0 ;;
        none)
          return 0 ;;
      esac

      IFS=',' read -r -a toks <<<"$spec"
      for tok in "''${toks[@]}"; do
        if [[ "$tok" =~ ^[0-9]+$ ]]; then
          if ! jq -e --arg t "$type" --argjson id "$tok" \
               '.tracks[] | select(.type == $t and .id == $id)' <<<"$json" >/dev/null; then
            echo "  '$tok' is not a valid $type track ID."
            return 1
          fi
          RESOLVED+=("$tok")
        else
          mapfile -t m < <(jq -r --arg t "$type" --arg l "$tok" \
            '.tracks[] | select(.type == $t and (.properties.language // "und") == $l) | .id' \
            <<<"$json")
          if [ "''${#m[@]}" -eq 0 ]; then
            echo "  no $type track with language '$tok'."
            return 1
          fi
          RESOLVED+=("''${m[@]}")
        fi
      done

      if [ "''${#RESOLVED[@]}" -gt 0 ]; then
        mapfile -t RESOLVED < <(printf '%s\n' "''${RESOLVED[@]}" | sort -nu)
      fi
    }

    # ask TYPE PROMPT JSON -> sets SPEC (validated)
    ask() {
      local type="$1" prompt="$2" json="$3" input
      while true; do
        read -r -p "$prompt" input
        input="''${input// /}"
        input="''${input,,}"
        if [ -z "$input" ]; then input="all"; fi
        if resolve "$type" "$input" "$json"; then
          SPEC="$input"
          return 0
        fi
      done
    }

    # make_args JSON -> fills args[] from audio_spec / sub_spec; returns 1 if
    # the saved specs don't fit this file.
    make_args() {
      local json="$1" n_a n_s
      args=()
      n_a="$(count_type audio "$json")"
      n_s="$(count_type subtitles "$json")"

      if [ "$n_a" -gt 1 ]; then
        [ -n "$audio_spec" ] || return 1
        resolve audio "$audio_spec" "$json" || return 1
        if [ "''${#RESOLVED[@]}" -eq 0 ]; then
          args+=(--no-audio)
        else
          args+=(--audio-tracks "$(join_csv "''${RESOLVED[@]}")")
          # keep the source's default audio track if it survived the selection,
          # otherwise make the first kept track the default; clear the rest
          local id def
          def=$(jq -r --argjson ids "$(printf '%s\n' "''${RESOLVED[@]}" | jq -sc .)" \
            '[.tracks[] | select(.type == "audio" and .properties.default_track and (.id | IN($ids[])))]
             | (.[0].id // empty)' <<<"$json")
          def="''${def:-''${RESOLVED[0]}}"
          for id in "''${RESOLVED[@]}"; do
            if [ "$id" = "$def" ]; then
              args+=(--default-track-flag "$id:1")
            else
              args+=(--default-track-flag "$id:0")
            fi
          done
        fi
      fi

      if [ "$n_s" -ge 1 ]; then
        [ -n "$sub_spec" ] || return 1
        resolve subtitles "$sub_spec" "$json" || return 1
        if [ "''${#RESOLVED[@]}" -eq 0 ]; then
          # no subtitles left, so the embedded fonts are useless too
          args+=(--no-subtitles --no-attachments)
        else
          args+=(--subtitle-tracks "$(join_csv "''${RESOLVED[@]}")")
        fi
      fi
      return 0
    }

    # ------------------------------------------------------------------- main

    apply_all=0
    saved_sig=""
    audio_spec=""
    sub_spec=""
    total="''${#files[@]}"

    for i in "''${!files[@]}"; do
      f="''${files[$i]}"
      base="''${f##*/}"
      remaining=$(( total - i - 1 ))

      echo
      if [ -t 1 ]; then
        printf '\033[1m%s (%d/%d)\033[0m\n' "$base" "$((i + 1))" "$total"
      else
        printf '%s (%d/%d)\n' "$base" "$((i + 1))" "$total"
      fi

      if [ -e "$outdir/$base" ] && [ "$force" -eq 0 ]; then
        echo "-> $outdir/$base already exists, skipping (use -f to overwrite)."
        continue
      fi

      # mkvmerge -J exits 1 on warnings but still prints valid JSON
      rc=0
      json="$(mkvmerge -J "$f")" || rc=$?
      if [ "$rc" -ge 2 ] || ! jq -e . >/dev/null 2>&1 <<<"$json"; then
        echo "!! could not read $base (exit $rc):"
        echo "$json" | head -5 | sed 's/^/   /'
        continue
      fi

      show_tracks "$json"
      sig="$(jq -r '[.tracks[] | "\(.id):\(.type)"] | join(" ")' <<<"$json")"
      n_audio="$(count_type audio "$json")"
      n_sub="$(count_type subtitles "$json")"

      args=()
      done_auto=0

      if [ "$apply_all" -eq 1 ]; then
        ok=1
        # numeric IDs only make sense for an identical track layout
        if [[ "$audio_spec,$sub_spec" =~ (^|,)[0-9]+(,|$) ]] && [ "$sig" != "$saved_sig" ]; then
          ok=0
        fi
        if [ "$ok" -eq 1 ] && make_args "$json"; then
          done_auto=1
          echo "-> Using your saved choices (audio: ''${audio_spec:-n/a}, subs: ''${sub_spec:-n/a})"
        else
          echo "!! Saved choices don't fit this file. Please choose again."
          apply_all=0
        fi
      fi

      if [ "$done_auto" -eq 0 ]; then
        audio_spec=""
        sub_spec=""

        if [ "$n_audio" -gt 1 ]; then
          ask audio "Audio to keep (ID): " "$json"
          audio_spec="$SPEC"
        fi
        if [ "$n_sub" -ge 1 ]; then
          ask subtitles "Subtitles to keep (ID): " "$json"
          sub_spec="$SPEC"
        fi

        make_args "$json"

        if [ "$remaining" -gt 0 ]; then
          read -r -p "Apply to the remaining $remaining file(s)? [Y/n]: " yn
          if [[ -z "$yn" || "$yn" =~ ^[Yy]$ ]]; then
            apply_all=1
            saved_sig="$sig"
          fi
        fi
      fi

      tmp="$outdir/$base.partial"
      cmd=(mkvmerge -o "$tmp" "''${args[@]}" "$f")

      if [ "$dry_run" -eq 1 ]; then
        printf 'DRY RUN: '; printf '%q ' "''${cmd[@]}"; echo
        tmp=""
        continue
      fi

      rc=0
      "''${cmd[@]}" || rc=$?
      case "$rc" in
        0) mv -f "$tmp" "$outdir/$base" ;;
        1) echo "   (finished with warnings: $base)"; mv -f "$tmp" "$outdir/$base" ;;
        *) echo "!! mkvmerge failed (exit $rc): $base"; rm -f "$tmp" ;;
      esac
      tmp=""
    done
  '';
}
