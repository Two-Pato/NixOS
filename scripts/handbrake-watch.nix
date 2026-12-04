{ pkgs }:

pkgs.writeShellApplication {
  name = "handbrake-watch";

  runtimeInputs = with pkgs; [
    handbrake
    coreutils
    findutils
  ];

  text = ''
    wait_stable() {
      local last=-1 now mtime
      while [ -e "$1" ]; do
        now=$(stat -c %s "$1")
        mtime=$(stat -c %Y "$1")
        if [ "$now" = "$last" ] && [ $(( $(date +%s) - mtime )) -gt 30 ]; then
          return 0
        fi
        last=$now
        sleep 30
      done
      return 1
    }

    cleanup_dirs() {
      local d
      d=$(dirname "$IN_DIR/$1")
      while [ "$d" != "$IN_DIR" ] && [ "$d" != "/" ]; do
        rmdir "$d" 2>/dev/null || break
        d=$(dirname "$d")
      done
    }

    while IFS= read -r -d "" f; do
      [ -e "$f" ] || continue
      wait_stable "$f" || continue

      rel="''${f#"$IN_DIR"/}"
      reldir=$(dirname "$rel")
      name=$(basename "$rel")
      base="''${name%.*}"

      mkdir -p "$OUT_DIR/$reldir"
      target="$OUT_DIR/$reldir/$base.$OUT_EXT"
      tmp="$OUT_DIR/$reldir/$base.partial.$OUT_EXT"

      if HandBrakeCLI \
           --preset-import-file "$PRESET_FILE" \
           --preset "$PRESET_NAME" \
           -i "$f" -o "$tmp" </dev/null; then
        mv "$tmp" "$target"
        mkdir -p "$DONE_DIR/$reldir"
        mv "$f" "$DONE_DIR/$rel"
      else
        rm -f "$tmp"
        mkdir -p "$FAILED_DIR/$reldir"
        mv "$f" "$FAILED_DIR/$reldir/"
      fi
      cleanup_dirs "$rel"
    done < <(find "$IN_DIR" -type f ! -name '.*' \( -iname '*.mkv' -o -iname '*.mp4' -o -iname '*.avi' -o -iname '*.m2ts' -o -iname '*.ts' \) -print0 | sort -z)
  '';
}
