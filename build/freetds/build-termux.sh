#!/data/data/com.termux/files/usr/bin/bash
#
# build-termux.sh — Build & install FreeTDS for Termux
#
# Usage:
#   ./build-termux.sh [source_dir]
#
# Defaults to the directory containing this script.
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SOURCE_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
PREFIX="${TERMUX_PREFIX:-/data/data/com.termux/files/usr}"
# Derive the host triple from config.guess instead of hardcoding it, so the
# script works on any Termux architecture (aarch64, arm, x86_64, …).
if HOST_TRIPLE="$(./config.guess 2>/dev/null)" && [ -n "$HOST_TRIPLE" ]; then
  :
else
  echo "WARNING: ./config.guess failed, falling back to uname -m"
  HOST_TRIPLE="$(uname -m)-unknown-linux-android"
fi
JOBS="${MAKEJOBS:-1}"   # Termux make job-server can hit "duping jobs pipe" errors

cd "$SOURCE_DIR"

# Ensure ~/.local/bin is early in PATH so our symlink-forcing ln wrapper
# (if installed at ~/.local/bin/ln) is used instead of the real ln during
# the build. Termux cannot create hardlinks, so builds that call ln without
# -s would otherwise fail.
if [ -d "$HOME/.local/bin" ]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

echo "==> FreeTDS Termux build script"
echo "    SOURCE_DIR : $SOURCE_DIR"
echo "    PREFIX     : $PREFIX"
echo "    HOST       : $HOST_TRIPLE"
echo "    JOBS       : $JOBS"

# ---------------------------------------------------------------------------
# Sanity checks
# ---------------------------------------------------------------------------
command -v clang   >/dev/null || { echo "ERROR: clang not found";   exit 1; }
command -v make    >/dev/null || { echo "ERROR: make not found";    exit 1; }
command -v pkg-config >/dev/null || { echo "ERROR: pkg-config not found"; exit 1; }

echo "==> Checking dependencies ..."
pkg-config --exists openssl && echo "    openssl   : OK" || { echo "ERROR: openssl dev files missing"; exit 1; }
pkg-config --exists odbcinst && echo "    unixODBC  : OK" || echo "    unixODBC  : not found (ODBC support will be disabled)"
test -f "$PREFIX/include/iconv.h" && echo "    iconv.h   : OK" || { echo "ERROR: iconv.h missing (install libiconv)"; exit 1; }

# ---------------------------------------------------------------------------
# Configure
# ---------------------------------------------------------------------------
echo "==> Configuring FreeTDS ..."
CC=clang CFLAGS="-O2" ./configure \
  --prefix="$PREFIX" \
  --host="$HOST_TRIPLE" \
  --sysconfdir="$PREFIX/etc" \
  --localstatedir="$PREFIX/var" \
  --enable-msdblib \
  --enable-shared=yes \
  --enable-static=no \
  --with-openssl=yes

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------
echo "==> Building (make -j$JOBS) ..."
make -j"$JOBS"

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------
echo "==> Installing to $PREFIX ..."
make install

# ---------------------------------------------------------------------------
# Verify
# ---------------------------------------------------------------------------
echo "==> Verifying installation ..."
TSQL="$PREFIX/bin/tsql"
test -x "$TSQL" || { echo "ERROR: tsql not installed"; exit 1; }

echo "    tsql -C output:"
"$TSQL" -C

echo ""
echo "==> Done. FreeTDS is installed."
echo "    Libraries : $PREFIX/lib/libsybdb.so, $PREFIX/lib/libtdsodbc.so"
echo "    Headers   : $PREFIX/include/sybdb.h, ..."
echo "    Config    : $PREFIX/etc/freetds.conf"
echo ""
echo "    Test a connection with: tsql -H <hostname> -p <port> -U <user> -P <pass>"
