#!/usr/bin/env sh
set -e
APP=tilt
GHUSER=tilt-dev
MIRROR=https://github.com/${GHUSER}/${APP}/releases/download

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

dl() {
    ver=$1
    lchecksums=$2
    os=$3
    arch=$4
    archive_type=${5:-tar.gz}
    platform="${os}.${arch}"
    file="${APP}.${ver}.${platform}.${archive_type}"
    url="${MIRROR}/v${ver}/${file}"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lchecksums")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for ${file} in ${MIRROR}/v${ver}/checksums.txt" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    # https://github.com/tilt-dev/tilt/releases/download/v0.33.22/checksums.txt
    url="${MIRROR}/v${ver}/checksums.txt"
    lchecksums="${TMP}/${APP}_${ver}_checksums.txt"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$url"

    printf "  # %s\n" "$url"
    printf "  '%s':\n" "$ver"

    dl "$ver" "$lchecksums" mac arm64
    dl "$ver" "$lchecksums" mac x86_64
    dl "$ver" "$lchecksums" linux arm
    dl "$ver" "$lchecksums" linux arm64
    dl "$ver" "$lchecksums" linux x86_64
    dl "$ver" "$lchecksums" windows x86_64 zip
}

for v in "${@:-0.37.9}"; do
    dl_ver "$v"
done
