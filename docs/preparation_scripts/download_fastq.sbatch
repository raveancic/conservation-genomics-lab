#!/bin/bash
#SBATCH --job-name=download_goat_fastq
#SBATCH --partition=cpuq
#SBATCH --time=24:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2000M
#SBATCH --array=1-24%3
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%A_%a.log

set -euo pipefail

MANIFEST="metadata/selected_fastq.tsv"

LINE=$(sed -n "$((SLURM_ARRAY_TASK_ID + 1))p" "$MANIFEST")

IFS=$'\t' read -r SAMPLE RUN MATE URL BYTES MD5 <<< "$LINE"

[[ "$RUN" =~ ^ERR[0-9]+$ ]]
[[ "$MATE" =~ ^[12]$ ]]
[[ "$URL" == http://ftp.sra.ebi.ac.uk/* ]]
[[ "$BYTES" =~ ^[0-9]+$ ]]
[[ "$MD5" =~ ^[[:xdigit:]]{32}$ ]]

FILENAME="${RUN}_${MATE}.fastq.gz"
OUTPUT="raw_fastq/${FILENAME}"
PARTIAL="${OUTPUT}.part"

echo "Sample: $SAMPLE"
echo "Run: $RUN"
echo "Mate: $MATE"
echo "URL: $URL"
echo "Expected bytes: $BYTES"
echo "Started: $(date)"

# Prevent concurrent downloads of the same file
exec 9>"logs/${RUN}_${MATE}.lock"
flock -n 9

# Validate existing files
if [[ -f "$OUTPUT" ]]; then

    [[ $(stat -c %s "$OUTPUT") -eq "$BYTES" ]]

    printf '%s  %s\n' "$MD5" "$OUTPUT" | md5sum -c -

    echo "ALREADY COMPLETE: $FILENAME"
    exit 0
fi

# Resume partial downloads
if [[ ! -f "$PARTIAL" ]] || \
   [[ $(stat -c %s "$PARTIAL") -lt "$BYTES" ]]; then

    wget -c \
        --tries=20 \
        --waitretry=30 \
        --timeout=120 \
        --progress=dot:giga \
        -O "$PARTIAL" \
        "$URL"
fi

# Validate downloaded file
[[ $(stat -c %s "$PARTIAL") -eq "$BYTES" ]]

printf '%s  %s\n' "$MD5" "$PARTIAL" | md5sum -c -

# Finalise only after validation
mv "$PARTIAL" "$OUTPUT"

echo "COMPLETED: $SAMPLE $FILENAME | $(date)"
