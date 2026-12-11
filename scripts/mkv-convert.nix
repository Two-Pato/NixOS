{ pkgs }:

pkgs.writeShellApplication {
  name = "mkv-convert";

  runtimeInputs = with pkgs; [
    mkvtoolnix
    coreutils
    findutils
    gnugrep
  ];

  text = ''
    mkdir -p mux

    find . -type f -name '*.mkv' -not -path './mux/*' -print0 |
    while IFS= read -r -d "" filename; do
      info="$(mkvmerge -i "$filename")"

      # grep -c exits 1 on zero matches, so guard it for set -e / pipefail
      audio_count="$(grep -c ': audio' <<< "$info" || true)"
      subtitle_count="$(grep -c ': subtitles' <<< "$info" || true)"

      out="mux/$filename"
      mkdir -p "$(dirname "$out")"

      if [ "$subtitle_count" -eq 0 ]; then
        # No subtitles at all
        mkvmerge \
          --output "$out" \
          --language 0:ja --track-name '0:Video'    --default-track 0:yes \
          --language 1:ja --track-name '1:Japanese' --default-track 1:yes \
          --language 2:en --track-name '2:English'  --default-track 2:yes \
          '(' "$filename" ')' \
          --track-order 0:0,0:1,0:2

      elif [ "$audio_count" -ge 2 ]; then
        # Two soundtracks + English subs (forced)
        mkvmerge \
          --output "$out" \
          --language 0:ja --track-name '0:Video'             --default-track 0:yes \
          --language 1:ja --track-name '1:Japanese'          --default-track 1:yes \
          --language 2:ja --track-name '2:Japanese Surround' --default-track 2:no \
          --language 3:en --track-name '3:English'           --default-track 3:yes --forced-display-flag 3:yes \
          '(' "$filename" ')' \
          --track-order 0:0,0:1,0:2,0:3

      else
        # Single Japanese + English subs (forced)
        mkvmerge \
          --output "$out" \
          --language 0:ja --track-name '0:Video'    --default-track 0:yes \
          --language 1:ja --track-name '1:Japanese' --default-track 1:yes \
          --language 2:en --track-name '2:English'  --default-track 2:yes --forced-display-flag 2:yes \
          '(' "$filename" ')' \
          --track-order 0:0,0:1,0:2
      fi
    done
  '';
}
