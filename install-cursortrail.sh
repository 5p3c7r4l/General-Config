#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com"
SRC_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/cursor-trail-src"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cursortrail"
BIN_DIR="$HOME/.local/bin"

echo "==> Fetching nayutalienx/cursor-trail..."
rm -rf "$SRC_DIR"
git clone --depth 1 "$REPO_URL" "$SRC_DIR"

echo "==> Building Release binary (unpatched upstream source)..."
mkdir -p "$SRC_DIR/build"
cmake -S "$SRC_DIR" -B "$SRC_DIR/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "$SRC_DIR/build" -j"$(nproc)"

echo "==> Installing binary and assets to $APP_DIR..."
mkdir -p "$APP_DIR" "$BIN_DIR"
BIN_PATH=$(find "$SRC_DIR/build" -maxdepth 2 -type f -executable -name "CursorTrail" | head -n 1)
TEX_PATH=$(find "$SRC_DIR" -name "cursortrail.png" | head -n 1)

if [[ -z "$BIN_PATH" ]]; then
  echo "Error: Compiled CursorTrail binary not found." >&2
  exit 1
fi

install -m 755 "$BIN_PATH" "$APP_DIR/CursorTrail.bin"
if [[ -n "$TEX_PATH" ]]; then
  install -m 644 "$TEX_PATH" "$APP_DIR/cursortrail.png"
fi

echo "==> Creating portable launcher wrapper at $BIN_DIR/CursorTrail..."
cat <<'EOF' >"$BIN_DIR/CursorTrail"
#!/usr/bin/env bash
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cursortrail"
cd "$APP_DIR" || exit 1

# Override OpenGL version only on older Intel GPUs capped below OpenGL 4.6
if command -v lspci >/dev/null 2>&1; then
    if lspci | grep -iE 'VGA|3D|Display' | grep -iqE 'Ivy Bridge|Haswell|HD Graphics (2500|4000|4200|4400|4600|5000)'; then
        export MESA_GL_VERSION_OVERRIDE=4.6
        export MESA_GLSL_VERSION_OVERRIDE=460
    fi
fi

exec ./CursorTrail.bin "$@"
EOF
chmod +x "$BIN_DIR/CursorTrail"

echo "==> Cleaning up temporary build files..."
rm -rf "$SRC_DIR"

echo "Done! Launch from anywhere with: CursorTrail --particles 1024"
