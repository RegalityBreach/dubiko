
#!/usr/bin/env bash
set -Eeuo pipefail

# Build a self-contained Windows distribution.

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
LOVE_DIR="/home/regal/love"
OUTPUT_DIR="$PROJECT_DIR/bin/windows/dubiko"
DIST_ARCHIVE="$PROJECT_DIR/bin/windows/dubiko.zip"

GAME_LOVE=""

error() {
    echo "Error: $*" >&2
    exit 1
}

cleanup() {
    if [[ -n "$GAME_LOVE" && -f "$GAME_LOVE" ]]; then
        rm -f -- "$GAME_LOVE"
    fi
}
trap cleanup EXIT

# Check dependencies.
command -v 7z >/dev/null 2>&1 || error "7z is required."

[[ -f "$PROJECT_DIR/main.lua" ]] ||
    error "main.lua was not found in the project root."

[[ -f "$LOVE_DIR/love.exe" ]] ||
    error "Missing $LOVE_DIR/love.exe"

# Validate Windows runtime files.
required_files=(
    SDL2.dll
    OpenAL32.dll
    love.dll
    lua51.dll
    mpg123.dll
    msvcp120.dll
    msvcr120.dll
    license.txt
)

for file in "${required_files[@]}"; do
    [[ -f "$LOVE_DIR/$file" ]] ||
        error "Missing runtime file: $LOVE_DIR/$file"
done

# Prepare output.
rm -rf -- "$OUTPUT_DIR"
rm -f -- "$DIST_ARCHIVE"

mkdir -p -- "$OUTPUT_DIR"

# Create the .love archive using ZIP compression.
GAME_LOVE="$(mktemp --suffix=.love)"
rm -f -- "$GAME_LOVE"

echo "Creating game archive..."

(
    cd "$PROJECT_DIR"

    7z a \
        -tzip \
        -mx=9 \
        "$GAME_LOVE" \
        . \
        -xr!.git \
        -xr!bin \
        -x!.gitignore \
        -x!*.love \
        -x!.DS_Store \
        -x!*/.DS_Store
)

# Verify archive.
7z t "$GAME_LOVE" >/dev/null ||
    error "Game archive validation failed."

echo "Game archive created successfully."

# Copy the official Windows LÖVE distribution.
echo "Copying Windows runtime..."

cp -a "$LOVE_DIR/." "$OUTPUT_DIR/"

# Fuse the game archive into the Windows executable.
echo "Creating fused executable..."

cat "$LOVE_DIR/love.exe" "$GAME_LOVE" > "$OUTPUT_DIR/dubiko.exe"

# Remove standalone LÖVE executables.
rm -f -- "$OUTPUT_DIR/love.exe"
rm -f -- "$OUTPUT_DIR/lovec.exe"

# Verify the fused executable.
[[ -s "$OUTPUT_DIR/dubiko.exe" ]] ||
    error "Failed to create dubiko.exe"

# Create final distributable ZIP.
echo "Creating Windows distribution archive..."

(
    cd "$OUTPUT_DIR"

    7z a \
        -tzip \
        -mx=9 \
        "$DIST_ARCHIVE" \
        .
)

# Verify final distribution.
7z t "$DIST_ARCHIVE" >/dev/null ||
    error "Distribution archive validation failed."

echo
echo "Windows build created successfully:"
echo "Directory: $OUTPUT_DIR"
echo "Archive:   $DIST_ARCHIVE"
