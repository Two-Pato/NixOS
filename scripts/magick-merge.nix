{ pkgs }:

pkgs.writeShellApplication {
  name = "magick-merge";

  runtimeInputs = with pkgs; [
    imagemagick
    coreutils
  ];

  text = ''
    # Merge numbered images (1.png, 2.jpg, 3.webp, ...) into one image.
    #
    # Usage: magick-merge [-v] [-d dir] [-o output]
    #   -v         stack vertically (default: side by side)
    #   -d dir     folder containing the images (default: .)
    #   -o output  output file (default: merged.png)

    FOLDER="."
    OUTPUT="merged.png"
    APPEND="+append"
    EXTS=(png jpg jpeg webp avif tiff tif bmp gif PNG JPG JPEG WEBP AVIF TIFF TIF BMP GIF)

    while getopts "vd:o:" opt; do
      case "$opt" in
        v) APPEND="-append" ;;
        d) FOLDER="$OPTARG" ;;
        o) OUTPUT="$OPTARG" ;;
        *) echo "Usage: magick-merge [-v] [-d dir] [-o output]" >&2; exit 1 ;;
      esac
    done

    echo "==> Counting images in $FOLDER ..."
    files=()
    i=1
    while true; do
      found=""
      for ext in "''${EXTS[@]}"; do
        if [[ -f "$FOLDER/$i.$ext" ]]; then
          found="$FOLDER/$i.$ext"
          break
        fi
      done
      [[ -z "$found" ]] && break
      echo "  $found"
      files+=("$found")
      i=$((i + 1))
    done

    if [[ ''${#files[@]} -eq 0 ]]; then
      echo "No numbered images (1.png, 2.png, ...) in $FOLDER."
      exit 1
    fi

    # Side by side: match heights. Stacked: match widths.
    if [[ "$APPEND" == "+append" ]]; then
      DIM="%h"; LABEL="height"
    else
      DIM="%w"; LABEL="width"
    fi

    MAX=0
    for f in "''${files[@]}"; do
      size=$(magick identify -format "$DIM" "''${f}[0]")
      if (( size > MAX )); then MAX=$size; fi
    done

    if [[ "$APPEND" == "+append" ]]; then
      RESIZE="x$MAX"
    else
      RESIZE="''${MAX}x"
    fi

    echo "==> Scaling all images to $LABEL $MAX px (keeping ratio) ..."
    echo "==> Merging ''${#files[@]} image(s) into $OUTPUT ..."
    magick "''${files[@]}" -resize "$RESIZE" -background none "$APPEND" "$OUTPUT"

    echo "Done! Merged file: $OUTPUT"
  '';
}
