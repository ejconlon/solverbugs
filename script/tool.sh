#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat >&2 <<'EOF'
Usage: tool.sh <cvc5|ethos> <version> [args...]

Downloads an official release binary for cvc5 or ethos into the local
gitignored cache (.bin/) on first use, verifies its SHA-256 archive hash
against pinned release digests, and executes it with [args...].

Pinned versions:
  cvc5:  1.5.0, 1.4.2, 1.4.1
  ethos: 0.3.0, 0.2.5, 0.2.4

Environment:
  SOLVERBUGS_BIN_DIR  Override the cache directory (default: <repo>/.bin)
EOF
    exit 2
}

if [ "$#" -lt 2 ]; then
    usage
fi

TOOL="$1"
VERSION="$2"
shift 2

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN_ROOT="${SOLVERBUGS_BIN_DIR:-$ROOT_DIR/.bin}"

case "$TOOL" in
    cvc5|ethos) ;;
    *)
        echo "tool.sh: unsupported tool '$TOOL' (expected 'cvc5' or 'ethos')" >&2
        exit 2
        ;;
esac

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS:$ARCH" in
    Linux:x86_64|Linux:amd64)   PLAT="linux-x86_64" ;;
    Linux:aarch64|Linux:arm64)  PLAT="linux-arm64" ;;
    Darwin:x86_64)              PLAT="macos-x86_64" ;;
    Darwin:arm64)               PLAT="macos-arm64" ;;
    *)
        echo "tool.sh: unsupported platform ${OS}/${ARCH}" >&2
        exit 1
        ;;
esac

# Pinned SHA-256 digests for the 3 most recent official releases of cvc5 and ethos.
case "$TOOL:$VERSION:$PLAT" in
    # cvc5 1.5.0
    cvc5:1.5.0:linux-x86_64)  EXPECTED_SHA256="1627d6a1debbb64d1f7ae3659233d8e14e1ac53db22c1f4e5663da8972ddd6a6" ;;
    cvc5:1.5.0:linux-arm64)   EXPECTED_SHA256="c45433d352b5ca1af8ccbccd222cc2e2fa4e7b0d83a7a86372e02e2d49883f7e" ;;
    cvc5:1.5.0:macos-x86_64)  EXPECTED_SHA256="5eafe31654d60024bc8c125241a21ed815acffcf996cbadb894530773e9637c1" ;;
    cvc5:1.5.0:macos-arm64)   EXPECTED_SHA256="6958a0816f2dffda05ba1fa576e4614fceeaf58651132c5e5100860f304694de" ;;
    # cvc5 1.4.2
    cvc5:1.4.2:linux-x86_64)  EXPECTED_SHA256="7eb18f8c814c36a46c5a7d003983e9cfbc4b0a9828d6dd596239291bd4cc61d8" ;;
    cvc5:1.4.2:linux-arm64)   EXPECTED_SHA256="765ebee59d9e5efccb60a445fa66fbddfb07a8de9fe7a5b6d128e5c2aafec974" ;;
    cvc5:1.4.2:macos-x86_64)  EXPECTED_SHA256="f2bbbfe089c77c4a676dd05f262eee86b9718c32374c424138c416024ff42477" ;;
    cvc5:1.4.2:macos-arm64)   EXPECTED_SHA256="24397f7d022e755876ca836193d4c5f9c1d4326f0f6c01f7d7fc1ddd6bc5096c" ;;
    # cvc5 1.4.1
    cvc5:1.4.1:linux-x86_64)  EXPECTED_SHA256="2f8efe58fe27ba7bccbb504533f690b9312d69da14192712460e4a19231f02a1" ;;
    cvc5:1.4.1:linux-arm64)   EXPECTED_SHA256="0939d2c47612391af49b6113edeef92352f46839f6b16cb2521eaf7c673cbc82" ;;
    cvc5:1.4.1:macos-x86_64)  EXPECTED_SHA256="1da9916d5d9b8f2c02100b72026b39111b49b4992ce96e30b3bc079abb816070" ;;
    cvc5:1.4.1:macos-arm64)   EXPECTED_SHA256="9d43271585ef33a477c79069ca0d5b02af585cafc1a2388d1cd612e00f459f9f" ;;
    # ethos 0.3.0
    ethos:0.3.0:linux-x86_64) EXPECTED_SHA256="b275223b2823b30117c9ad8a8080470634d48920c13d5b807f338c919242dcf8" ;;
    ethos:0.3.0:linux-arm64)  EXPECTED_SHA256="c70e073689ab985086a15d102a136a836dfc6e5b23324be90bd3ee0c3b971165" ;;
    ethos:0.3.0:macos-x86_64) EXPECTED_SHA256="a2ca4de6d28c04973e1a50ff63520246fd4019ad2d809526b208e792bb2bd19a" ;;
    ethos:0.3.0:macos-arm64)  EXPECTED_SHA256="676c89c4fefb9ae9d70ca21794c9e2e9f3eaa17548092c6c53f4262280f6cc18" ;;
    # ethos 0.2.5
    ethos:0.2.5:linux-x86_64) EXPECTED_SHA256="5d9c41e53d97d918ccd682b0012032ba26994d964309328cddb4a20df116e296" ;;
    ethos:0.2.5:linux-arm64)  EXPECTED_SHA256="736eb758f69da12a72962ee0bf9203127f82267ec54668162b2b17f7fe207832" ;;
    ethos:0.2.5:macos-x86_64) EXPECTED_SHA256="62c38fed23211e28b0b8a041929b56c6f6ea18bcc4d0df9032148b8c80c551ad" ;;
    ethos:0.2.5:macos-arm64)  EXPECTED_SHA256="6eb6ddf21a5c9b129d07a2ad59e3b4bbd4ba3cbdd3066111a5cf1bd729094edc" ;;
    # ethos 0.2.4
    ethos:0.2.4:linux-x86_64) EXPECTED_SHA256="1582fd32d7ef8ae7b8d82b3da92fcc542939a4941402a9a71cf8b33a06a3d8bc" ;;
    ethos:0.2.4:linux-arm64)  EXPECTED_SHA256="829826f991bea3bfcc2330305a6b030bec834dddb1f35ba3cd209af2d792d332" ;;
    ethos:0.2.4:macos-x86_64) EXPECTED_SHA256="6a7bb7b65b91b1ba25f31d9e72a461309b98bf356b823b3ee40bcfbe08ad59be" ;;
    ethos:0.2.4:macos-arm64)  EXPECTED_SHA256="18717d16c7f33cafba0b82abb3c7ea6575da4a43873a2bb64ed94c979cea4021" ;;
    *)
        echo "tool.sh: unsupported or unpinned ${TOOL} version '${VERSION}' for ${PLAT}" >&2
        echo "tool.sh: pinned versions are cvc5 (1.5.0, 1.4.2, 1.4.1) and ethos (0.3.0, 0.2.5, 0.2.4)" >&2
        exit 1
        ;;
esac

TARGET_DIR="$BIN_ROOT/${TOOL}-${VERSION}"
BIN_PATH="$TARGET_DIR/$TOOL"

if [ -x "$BIN_PATH" ]; then
    exec "$BIN_PATH" "$@"
fi

case "$TOOL:$PLAT" in
    cvc5:linux-x86_64)
        ASSET_BASE="cvc5-Linux-x86_64-static"
        URL="https://github.com/cvc5/cvc5/releases/download/cvc5-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="${ASSET_BASE}/bin/cvc5"
        ;;
    cvc5:linux-arm64)
        ASSET_BASE="cvc5-Linux-arm64-static"
        URL="https://github.com/cvc5/cvc5/releases/download/cvc5-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="${ASSET_BASE}/bin/cvc5"
        ;;
    cvc5:macos-x86_64)
        ASSET_BASE="cvc5-macOS-x86_64-static"
        URL="https://github.com/cvc5/cvc5/releases/download/cvc5-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="${ASSET_BASE}/bin/cvc5"
        ;;
    cvc5:macos-arm64)
        ASSET_BASE="cvc5-macOS-arm64-static"
        URL="https://github.com/cvc5/cvc5/releases/download/cvc5-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="${ASSET_BASE}/bin/cvc5"
        ;;
    ethos:linux-x86_64)
        ASSET_BASE="ethos-linux-x86_64"
        URL="https://github.com/cvc5/ethos/releases/download/ethos-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="ethos"
        ;;
    ethos:linux-arm64)
        ASSET_BASE="ethos-linux-arm64"
        URL="https://github.com/cvc5/ethos/releases/download/ethos-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="ethos"
        ;;
    ethos:macos-x86_64)
        ASSET_BASE="ethos-macOS-x86_64"
        URL="https://github.com/cvc5/ethos/releases/download/ethos-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="ethos"
        ;;
    ethos:macos-arm64)
        ASSET_BASE="ethos-macOS-arm64"
        URL="https://github.com/cvc5/ethos/releases/download/ethos-${VERSION}/${ASSET_BASE}.zip"
        ARCHIVE_BIN="ethos"
        ;;
    *)
        echo "tool.sh: internal error mapping ${TOOL}:${PLAT}" >&2
        exit 1
        ;;
esac

sha256_file() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    else
        echo "tool.sh: neither sha256sum nor shasum is installed" >&2
        exit 1
    fi
}

mkdir -p "$BIN_ROOT"
TMP_DIR="$(mktemp -d "$BIN_ROOT/.download-${TOOL}-${VERSION}.XXXXXX")"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "tool.sh: downloading ${TOOL} ${VERSION} from ${URL}" >&2
if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 -o "$TMP_DIR/archive.zip" "$URL"
elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$TMP_DIR/archive.zip" "$URL"
else
    echo "tool.sh: neither curl nor wget is installed" >&2
    exit 1
fi

ACTUAL_SHA256="$(sha256_file "$TMP_DIR/archive.zip")"
if [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
    echo "tool.sh: SHA-256 mismatch for ${URL}" >&2
    echo "tool.sh: expected ${EXPECTED_SHA256}" >&2
    echo "tool.sh: actual   ${ACTUAL_SHA256}" >&2
    exit 1
fi

if ! command -v unzip >/dev/null 2>&1; then
    echo "tool.sh: unzip is required to extract ${URL}" >&2
    exit 1
fi

unzip -q "$TMP_DIR/archive.zip" -d "$TMP_DIR/extract"

EXTRACTED_BIN="$TMP_DIR/extract/$ARCHIVE_BIN"
if [ ! -f "$EXTRACTED_BIN" ]; then
    EXTRACTED_BIN="$(find "$TMP_DIR/extract" -type f -name "$TOOL" | head -n 1 || true)"
fi

if [ -z "$EXTRACTED_BIN" ] || [ ! -f "$EXTRACTED_BIN" ]; then
    echo "tool.sh: could not locate '${TOOL}' binary inside archive from ${URL}" >&2
    exit 1
fi

chmod +x "$EXTRACTED_BIN"
mkdir -p "$TMP_DIR/stage"
mv "$EXTRACTED_BIN" "$TMP_DIR/stage/$TOOL"

if [ ! -x "$BIN_PATH" ]; then
    mkdir -p "$TARGET_DIR"
    mv -f "$TMP_DIR/stage/$TOOL" "$BIN_PATH"
fi

exec "$BIN_PATH" "$@"
