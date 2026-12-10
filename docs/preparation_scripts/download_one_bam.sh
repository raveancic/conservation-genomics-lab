#!/usr/bin/env bash
set -euo pipefail

sample="$1"
url="$2"
bytes="$3"
md5="$4"

filename="${url##*/}"
output="bam/${filename}"
partial="${output}.part"

exec >> "logs/download_${sample}.log" 2>&1

echo "=== ${sample} | $(date) ==="

# Prevent concurrent downloads of the same BAM
exec 9>"logs/${sample}.lock"
flock -n 9 || exit 1

# Skip completed and validated files
if [[ -f "$output" ]]; then
    printf '%s  %s\n' "$md5" "$output" | md5sum -c -
    echo "Already downloaded"
    exit 0
fi

# Resume incomplete downloads
if [[ ! -f "$partial" ]] || [[ $(stat -c %s "$partial") -lt "$bytes" ]]; then
    wget -c \
        --tries=20 --waitretry=30 \
        --timeout=120 \
        --progress=dot:giga \
        -O "$partial" \
        "$url"
fi

# Validate file size and checksum
[[ $(stat -c %s "$partial") -eq "$bytes" ]]

printf '%s  %s\n' "$md5" "$partial" | md5sum -c -

samtools quickcheck -v "$partial"

mv "$partial" "$output"

echo "COMPLETED: ${sample} | $(date)"
