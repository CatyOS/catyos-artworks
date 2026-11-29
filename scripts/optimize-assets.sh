#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
DIST="$REPO_ROOT/dist"
SOURCE_ROOTS=(branding wallpapers boot desktop login-screen screenshots fonts)
WALLPAPER_WIDTHS=(480 960 1920)
WALLPAPER_QUALITIES=(80 82 85)

require_tools() {
    local tool
    for tool in find mkdir cp mktemp rm sort awk rsvg-convert cwebp; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            printf 'Error: required tool not found: %s\n' "$tool" >&2
            exit 1
        fi
    done
}

find_images() {
    find "$1" -type f \
        \( -iname '*.svg' -o -iname '*.png' -o -iname '*.jpg' \
           -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.tif' \
           -o -iname '*.tiff' \) \
        -print0
}

html_escape() {
    local value="$1"
    value="${value//&/\&amp;}"
    value="${value//</\&lt;}"
    value="${value//>/\&gt;}"
    value="${value//\"/\&quot;}"
    printf '%s' "$value"
}

url_encode_component() {
    local LC_ALL=C
    local value="$1" encoded="" character hex i
    for ((i = 0; i < ${#value}; i++)); do
        character="${value:i:1}"
        case "$character" in
            [a-zA-Z0-9._~-]) encoded+="$character" ;;
            *) printf -v hex '%%%02X' "'$character"; encoded+="$hex" ;;
        esac
    done
    printf '%s' "$encoded"
}

require_tools

if [[ -L "$DIST" ]]; then
    printf 'Error: refusing to replace symlink: %s\n' "$DIST" >&2
    exit 1
fi
if [[ -e "$DIST" && ! -d "$DIST" ]]; then
    printf 'Error: expected a directory but found a non-directory: %s\n' "$DIST" >&2
    exit 1
fi

TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/catyos-artwork-opt.XXXXXX")"
trap 'rm -rf -- "$TEMP_DIR"' EXIT

source_list="$TEMP_DIR/source-images.list"
directory_list="$TEMP_DIR/source-directories.list"
: > "$source_list"
: > "$directory_list"

for root in "${SOURCE_ROOTS[@]}"; do
    source_root="$REPO_ROOT/$root"
    if [[ -d "$source_root" ]]; then
        find_images "$source_root" >> "$source_list"
        find "$source_root" -type d -print0 >> "$directory_list"
    fi
done
sort -z -o "$source_list" "$source_list"
sort -z -o "$directory_list" "$directory_list"

declare -a planned_outputs=()
declare -a planned_sources=()
plan_output() {
    local output="$1" source="$2" i
    for ((i = 0; i < ${#planned_outputs[@]}; i++)); do
        if [[ "${planned_outputs[$i]}" == "$output" ]]; then
            printf 'Error: output collision:\n  %s\n  %s\n  -> %s\n' \
                "${planned_sources[$i]}" "$source" "$output" >&2
            return 1
        fi
    done
    planned_outputs+=("$output")
    planned_sources+=("$source")
}

while IFS= read -r -d '' source; do
    relative="${source#"$REPO_ROOT/"}"
    case "$relative" in
        wallpapers/website/*)
            stem="${relative%.*}"
            for width in "${WALLPAPER_WIDTHS[@]}"; do
                plan_output "$DIST/${stem}-${width}.webp" "$source"
            done
            ;;
        *)
            plan_output "$DIST/$relative" "$source"
            ;;
    esac
done < "$source_list"

rm -rf -- "$DIST"
mkdir -p -- "$DIST"

while IFS= read -r -d '' source_directory; do
    relative="${source_directory#"$REPO_ROOT/"}"
    mkdir -p -- "$DIST/$relative"
done < "$directory_list"

copied_images=0
generated_webps=0
while IFS= read -r -d '' source; do
    relative="${source#"$REPO_ROOT/"}"
    case "$relative" in
        wallpapers/website/*)
            stem="${relative%.*}"
            extension="${relative##*.}"
            extension="${extension,,}"
            for i in "${!WALLPAPER_WIDTHS[@]}"; do
                width="${WALLPAPER_WIDTHS[$i]}"
                quality="${WALLPAPER_QUALITIES[$i]}"
                output="$DIST/${stem}-${width}.webp"
                mkdir -p -- "${output%/*}"

                if [[ "$extension" == svg ]]; then
                    temporary_png="$(mktemp "$TEMP_DIR/wallpaper.XXXXXX.png")"
                    if ! rsvg-convert -f png -w "$width" -o "$temporary_png" "$source"; then
                        printf 'Error: SVG rasterization failed: %s (width %s)\n' \
                            "$source" "$width" >&2
                        exit 1
                    fi
                    if ! cwebp -quiet -q "$quality" "$temporary_png" -o "$output"; then
                        printf 'Error: WebP conversion failed: %s -> %s\n' \
                            "$source" "$output" >&2
                        exit 1
                    fi
                else
                    if ! cwebp -quiet -q "$quality" -resize "$width" 0 "$source" -o "$output"; then
                        printf 'Error: WebP conversion failed: %s -> %s\n' \
                            "$source" "$output" >&2
                        exit 1
                    fi
                fi
                printf 'Wallpaper: %s -> %s (%s px, q%s)\n' \
                    "$source" "${output#"$REPO_ROOT/"}" "$width" "$quality"
                generated_webps=$((generated_webps + 1))
            done
            ;;
        *)
            output="$DIST/$relative"
            mkdir -p -- "${output%/*}"
            if ! cp -- "$source" "$output"; then
                printf 'Error: failed to copy image: %s -> %s\n' "$source" "$output" >&2
                exit 1
            fi
            printf 'Copied image: %s -> %s\n' "$source" "${output#"$REPO_ROOT/"}"
            copied_images=$((copied_images + 1))
            ;;
    esac
done < "$source_list"

index_directories="$TEMP_DIR/index-directories.list"
find "$DIST" -type d -print0 > "$index_directories"
sort -z -o "$index_directories" "$index_directories"

index_pages=0
while IFS= read -r -d '' directory; do
    relative_directory="${directory#"$DIST"}"
    title_path="${relative_directory#/}"
    if [[ -n "$title_path" ]]; then
        title_path="/$title_path/"
    else
        title_path="/"
    fi
    escaped_title="$(html_escape "Index of $title_path")"

    parent_file="$TEMP_DIR/parent.html"
    entries_file="$TEMP_DIR/entries.html"
    child_directories="$TEMP_DIR/child-directories.list"
    child_images="$TEMP_DIR/child-images.list"
    : > "$parent_file"
    : > "$entries_file"

    if [[ -n "$relative_directory" ]]; then
        printf '  <a href="../">../</a>\n' > "$parent_file"
    fi

    find "$directory" -mindepth 1 -maxdepth 1 -type d -print0 > "$child_directories"
    sort -z -o "$child_directories" "$child_directories"
    while IFS= read -r -d '' child; do
        name="${child##*/}"
        escaped_name="$(html_escape "$name")"
        encoded_name="$(url_encode_component "$name")"
        printf '  <a href="./%s/">%s/</a>\n' "$encoded_name" "$escaped_name" >> "$entries_file"
    done < "$child_directories"

    find "$directory" -mindepth 1 -maxdepth 1 -type f \
        \( -iname '*.svg' -o -iname '*.png' -o -iname '*.jpg' \
           -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.tif' \
           -o -iname '*.tiff' \) \
        -print0 > "$child_images"
    sort -z -o "$child_images" "$child_images"
    while IFS= read -r -d '' image; do
        name="${image##*/}"
        escaped_name="$(html_escape "$name")"
        encoded_name="$(url_encode_component "$name")"
        printf '  <a href="./%s">%s</a>\n' "$encoded_name" "$escaped_name" >> "$entries_file"
    done < "$child_images"

    awk -v title="$escaped_title" -v parent="$parent_file" -v entries="$entries_file" '
        /<!-- INDEX_TITLE -->/ { printf "%s\n", title; next }
        /<!-- PARENT_ENTRY -->/ {
            while ((getline line < parent) > 0) print line
            close(parent)
            next
        }
        /<!-- DIRECTORY_ENTRIES -->/ {
            while ((getline line < entries) > 0) print line
            close(entries)
            next
        }
        { print }
    ' "$REPO_ROOT/index.html" > "$directory/index.html"
    index_pages=$((index_pages + 1))
done < "$index_directories"

printf '\nBuild complete: %s images copied, %s wallpaper variants generated, %s directory indexes created.\n' \
    "$copied_images" "$generated_webps" "$index_pages"
