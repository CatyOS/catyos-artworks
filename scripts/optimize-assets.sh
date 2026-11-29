#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
DIST="$REPO_ROOT/dist"

require_tools() {
    local tool
    for tool in dirname find mkdir cp mktemp rm stat sort awk rsvg-convert cwebp; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            printf 'Error: required tool not found: %s\n' "$tool" >&2
            exit 1
        fi
    done
}

require_tools

for input_dir in \
    "$REPO_ROOT/branding/logos/favicon" \
    "$REPO_ROOT/branding/logos/website" \
    "$REPO_ROOT/branding/logos/main" \
    "$REPO_ROOT/wallpapers/website"
do
    if [[ ! -d "$input_dir" ]]; then
        printf 'Error: required input directory not found: %s\n' "$input_dir" >&2
        exit 1
    fi
done

TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/catyos-artwork-opt.XXXXXX")"
trap 'rm -rf -- "$TEMP_DIR"' EXIT

find "$REPO_ROOT/branding/logos/favicon" -type f -iname '*.svg' -print0 > "$TEMP_DIR/favicon.list"
find "$REPO_ROOT/branding/logos/website" -type f -iname '*.svg' -print0 > "$TEMP_DIR/logo-website.list"
find "$REPO_ROOT/branding/logos/main" -type f -iname '*.svg' -print0 > "$TEMP_DIR/logo-main.list"
find "$REPO_ROOT/wallpapers/website" -type f -iname '*.svg' -print0 > "$TEMP_DIR/wallpapers.list"

declare -a favicon_sources=()
declare -a website_logo_sources=()
declare -a main_logo_sources=()
declare -a wallpaper_sources=()
declare -a screenshot_sources=()
mapfile -d '' -t favicon_sources < "$TEMP_DIR/favicon.list"
mapfile -d '' -t website_logo_sources < "$TEMP_DIR/logo-website.list"
mapfile -d '' -t main_logo_sources < "$TEMP_DIR/logo-main.list"
mapfile -d '' -t wallpaper_sources < "$TEMP_DIR/wallpapers.list"

if [[ -d "$REPO_ROOT/screenshots" ]]; then
    find "$REPO_ROOT/screenshots" -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) \
        -print0 > "$TEMP_DIR/screenshots.list"
    mapfile -d '' -t screenshot_sources < "$TEMP_DIR/screenshots.list"
fi

declare -a planned_outputs=()
declare -a planned_sources=()
collision_found=0

plan_output() {
    local output="$1"
    local source="$2"
    local i

    for ((i = 0; i < ${#planned_outputs[@]}; i++)); do
        if [[ "${planned_outputs[$i]}" == "$output" ]]; then
            printf 'Error: output filename collision:\n  %s\n  %s\n  -> %s\n' \
                "${planned_sources[$i]}" "$source" "$output" >&2
            collision_found=1
            return
        fi
    done

    planned_outputs+=("$output")
    planned_sources+=("$source")
}

for source in "${favicon_sources[@]}"; do
    relative="${source#"$REPO_ROOT/branding/logos/favicon/"}"
    plan_output "$DIST/branding/logos/favicon/$relative" "$source"
done
for source in "${website_logo_sources[@]}"; do
    relative="${source#"$REPO_ROOT/branding/logos/website/"}"
    plan_output "$DIST/branding/logos/website/$relative" "$source"
done
for source in "${main_logo_sources[@]}"; do
    relative="${source#"$REPO_ROOT/branding/logos/main/"}"
    plan_output "$DIST/branding/logos/main/$relative" "$source"
done

declare -a wallpaper_widths=(480 960 1920)
declare -a wallpaper_qualities=(80 82 85)
for source in "${wallpaper_sources[@]}"; do
    relative="${source#"$REPO_ROOT/wallpapers/website/"}"
    stem="${relative%.*}"
    for width in "${wallpaper_widths[@]}"; do
        plan_output "$DIST/wallpapers/website/${stem}-${width}.webp" "$source"
    done
done

for source in "${screenshot_sources[@]}"; do
    relative="${source#"$REPO_ROOT/screenshots/"}"
    stem="${relative%.*}"
    plan_output "$DIST/screenshots/${stem}.webp" "$source"
done

if (( collision_found )); then
    printf 'Error: resolve output collisions before generating assets.\n' >&2
    exit 1
fi

owned_output_dirs=(
    "$DIST/branding/logos/favicon"
    "$DIST/branding/logos/website"
    "$DIST/branding/logos/main"
    "$DIST/wallpapers/website"
    "$DIST/screenshots"
)

check_directory_path() {
    local path="$1"
    if [[ -L "$path" ]]; then
        printf 'Error: refusing to write through symlink: %s\n' "$path" >&2
        exit 1
    fi
    if [[ -e "$path" && ! -d "$path" ]]; then
        printf 'Error: expected a directory but found a non-directory: %s\n' "$path" >&2
        exit 1
    fi
}

check_directory_path "$DIST"
check_directory_path "$DIST/branding"
check_directory_path "$DIST/branding/logos"
check_directory_path "$DIST/wallpapers"
for output_dir in "${owned_output_dirs[@]}"; do
    check_directory_path "$output_dir"
done

# These output directories are owned by this script; clearing them drops stale generated assets.
rm -rf -- "${owned_output_dirs[@]}"
mkdir -p -- "${owned_output_dirs[@]}"

copied_svgs=0
generated_webps=0
conversion_failures=0

copy_svg_group() {
    local source_root="$1"
    local output_root="$2"
    shift 2
    local source relative output original_size generated_size

    for source in "$@"; do
        relative="${source#"$source_root/"}"
        output="$output_root/$relative"
        mkdir -p -- "${output%/*}"
        if ! cp -- "$source" "$output"; then
            printf 'Error: failed to copy SVG: %s -> %s\n' "$source" "$output" >&2
            conversion_failures=$((conversion_failures + 1))
            continue
        fi
        original_size="$(stat -c '%s' -- "$source")"
        generated_size="$(stat -c '%s' -- "$output")"
        printf 'Copied SVG: %s -> %s (%s -> %s bytes)\n' \
            "$source" "${output#"$REPO_ROOT/"}" "$original_size" "$generated_size"
        copied_svgs=$((copied_svgs + 1))
    done
}

copy_svg_group "$REPO_ROOT/branding/logos/favicon" "$DIST/branding/logos/favicon" "${favicon_sources[@]}"
copy_svg_group "$REPO_ROOT/branding/logos/website" "$DIST/branding/logos/website" "${website_logo_sources[@]}"
copy_svg_group "$REPO_ROOT/branding/logos/main" "$DIST/branding/logos/main" "${main_logo_sources[@]}"

for source in "${wallpaper_sources[@]}"; do
    relative="${source#"$REPO_ROOT/wallpapers/website/"}"
    stem="${relative%.*}"
    for i in "${!wallpaper_widths[@]}"; do
        width="${wallpaper_widths[$i]}"
        quality="${wallpaper_qualities[$i]}"
        output="$DIST/wallpapers/website/${stem}-${width}.webp"
        temporary_png="$(mktemp "$TEMP_DIR/wallpaper.XXXXXX.png")"
        mkdir -p -- "${output%/*}"

        if ! rsvg-convert -f png -w "$width" -o "$temporary_png" "$source"; then
            printf 'Error: SVG rasterization failed: %s (width %s)\n' "$source" "$width" >&2
            conversion_failures=$((conversion_failures + 1))
            continue
        fi
        if ! cwebp -quiet -q "$quality" "$temporary_png" -o "$output"; then
            printf 'Error: WebP conversion failed: %s -> %s\n' "$source" "$output" >&2
            rm -f -- "$output"
            conversion_failures=$((conversion_failures + 1))
            continue
        fi

        original_size="$(stat -c '%s' -- "$source")"
        generated_size="$(stat -c '%s' -- "$output")"
        printf 'Wallpaper: %s -> %s (%s -> %s bytes; %s px, q%s)\n' \
            "$source" "${output#"$REPO_ROOT/"}" "$original_size" "$generated_size" "$width" "$quality"
        generated_webps=$((generated_webps + 1))
    done
done

for source in "${screenshot_sources[@]}"; do
    relative="${source#"$REPO_ROOT/screenshots/"}"
    stem="${relative%.*}"
    output="$DIST/screenshots/${stem}.webp"
    mkdir -p -- "${output%/*}"

    # cwebp keeps the input dimensions unless resize options are supplied.
    if ! cwebp -quiet -q 82 "$source" -o "$output"; then
        printf 'Error: screenshot WebP conversion failed: %s -> %s\n' "$source" "$output" >&2
        rm -f -- "$output"
        conversion_failures=$((conversion_failures + 1))
        continue
    fi

    original_size="$(stat -c '%s' -- "$source")"
    generated_size="$(stat -c '%s' -- "$output")"
    printf 'Screenshot: %s -> %s (%s -> %s bytes)\n' \
        "$source" "${output#"$REPO_ROOT/"}" "$original_size" "$generated_size"
    generated_webps=$((generated_webps + 1))
done

printf '\nProcessing summary: %s SVGs copied, %s WebP images generated, %s failures.\n' \
    "$copied_svgs" "$generated_webps" "$conversion_failures"

if (( conversion_failures > 0 )); then
    exit 1
fi

html_escape() {
    local value="$1"
    value="${value//&/\&amp;}"
    value="${value//</\&lt;}"
    value="${value//>/\&gt;}"
    value="${value//\"/\&quot;}"
    printf '%s' "$value"
}

image_list="$TEMP_DIR/published-images.list"
gallery_file="$TEMP_DIR/gallery.html"
find "$DIST" -type f \
    \( -iname '*.svg' -o -iname '*.webp' -o -iname '*.png' -o -iname '*.jpg' \
       -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.avif' \) \
    -print0 > "$image_list"
sort -z -o "$image_list" "$image_list"

: > "$gallery_file"
current_directory=""
image_count=0
while IFS= read -r -d '' image; do
    relative="${image#"$DIST/"}"
    directory="${relative%/*}"
    filename="${relative##*/}"

    if [[ "$directory" != "$current_directory" ]]; then
        if [[ -n "$current_directory" ]]; then
            printf '    </div>\n  </section>\n' >> "$gallery_file"
        fi
        escaped_directory="$(html_escape "$directory")"
        printf '  <section>\n    <h2>%s</h2>\n    <div class="gallery">\n' \
            "$escaped_directory" >> "$gallery_file"
        current_directory="$directory"
    fi

    escaped_path="$(html_escape "$relative")"
    escaped_filename="$(html_escape "$filename")"
    printf '      <figure><a href="./%s"><img src="./%s" alt="%s" loading="lazy"><figcaption><strong>%s</strong><span>%s</span></figcaption></a></figure>\n' \
        "$escaped_path" "$escaped_path" "$escaped_filename" "$escaped_filename" "$escaped_path" \
        >> "$gallery_file"
    image_count=$((image_count + 1))
done < "$image_list"

if (( image_count == 0 )); then
    printf '    <p>No published images found.</p>\n' > "$gallery_file"
elif [[ -n "$current_directory" ]]; then
    printf '    </div>\n  </section>\n' >> "$gallery_file"
fi

awk -v listing="$gallery_file" '
    /<!-- GENERATED_GALLERY -->/ {
        while ((getline line < listing) > 0) print line
        close(listing)
        next
    }
    { print }
' "$REPO_ROOT/index.html" > "$DIST/index.html"
