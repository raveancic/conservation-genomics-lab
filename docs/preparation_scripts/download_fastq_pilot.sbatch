#!/bin/bash
#SBATCH --job-name=download_goat_fastq
#SBATCH --partition=cpuq
#SBATCH --time=24:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2000M
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%j.log

set -euo pipefail

RUN="ERR340344"

OUTDIR="/project/ham/alessandro.raveane/conservation-genomics-lab/raw_fastq"

BASE_URL="http://ftp.sra.ebi.ac.uk/vol1/fastq/ERR340/ERR340344"

METADATA="metadata/ERR340344.download.tsv"

mkdir -p "$OUTDIR"

echo "Running on $(hostname)"
echo "Started: $(date)"
echo "Run: $RUN"
echo "Output: $OUTDIR"

# Expected sizes from ENA
SIZES=(14965111572 14963870720)

# Retrieve official checksums, when available
CHECKSUMS=()

if [[ -s "$METADATA" ]]; then
    checksum_string=$(awk -F '\t' -v run="$RUN" \
        '$1 == run {print $4}' "$METADATA")

    IFS=';' read -ra CHECKSUMS <<< "$checksum_string"
fi

# Require official checksums unless explicitly overridden
if [[ ${#CHECKSUMS[@]} -ne 2 ]] || \
   [[ ! "${CHECKSUMS[0]:-}" =~ ^[[:xdigit:]]{32}$ ]] || \
   [[ ! "${CHECKSUMS[1]:-}" =~ ^[[:xdigit:]]{32}$ ]]; then

    if [[ "${ALLOW_NO_MD5:-0}" != "1" ]]; then
        echo "ERROR: Official ENA checksums unavailable."
        exit 1
    fi

    CHECKSUMS=()
    echo "WARNING: Using size and gzip integrity checks only."
fi

# Prevent concurrent downloads of the same run
exec 9>"logs/${RUN}_fastq.lock"
flock -n 9

# Download both mates sequentially
for mate in 1 2; do

    i=$((mate - 1))

    filename="${RUN}_${mate}.fastq.gz"
    url="${BASE_URL}/${filename}"

    output="${OUTDIR}/${filename}"
    partial="${output}.part"

    expected_bytes="${SIZES[$i]}"
    expected_md5="${CHECKSUMS[$i]:-}"

    echo "========================================"
    echo "Processing: $filename"
    echo "Expected bytes: $expected_bytes"

    if [[ -f "$output" ]]; then
        target="$output"
        echo "File already downloaded. Validating."

    else
        target="$partial"

        if [[ ! -f "$partial" ]] || \
           [[ $(stat -c %s "$partial") -lt "$expected_bytes" ]]; then

            wget -c \
                --tries=20 \
                --waitretry=30 \
                --timeout=120 \
                --progress=dot:giga \
                -O "$partial" \
                "$url"
        fi
    fi

    # Validate file size
    [[ $(stat -c %s "$target") -eq "$expected_bytes" ]]

    # Validate integrity
    if [[ -n "$expected_md5" ]]; then
        printf '%s  %s\n' "$expected_md5" "$target" \
            | md5sum -c -
    else
        gzip -t "$target"
    fi

    # Rename only after successful validation
    if [[ "$target" == "$partial" ]]; then
        mv "$partial" "$output"
    fi

    echo "COMPLETED: $filename | $(date)"
done

echo "========================================"
echo "Completed: $(date)"
