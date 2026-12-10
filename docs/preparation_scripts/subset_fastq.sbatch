#!/bin/bash
#SBATCH --job-name=subset_goat
#SBATCH --partition=cpuq
#SBATCH --time=03:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=6000M
#SBATCH --array=1-12%6
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%A_%a.log

set -eo pipefail

module load samtools/1.18
module load seqkit/2.8.2

set -u

LINE=$(sed -n "$((SLURM_ARRAY_TASK_ID + 1))p" metadata/bam_read_groups.tsv)

IFS=$'\t' read -r SAMPLE RUN PU LB <<< "$LINE"

[[ "$SAMPLE" == IRCA-* && "$RUN" =~ ^ERR[0-9]+$ ]]

URL=$(awk -v s="$SAMPLE" '$1 == s {print $2}' metadata/selected_bams.tsv)

BAM="bam/${URL##*/}"

[[ -s "$BAM" && -s "${BAM}.bai" ]]
[[ -s raw_fastq/${RUN}_1.fastq.gz && -s raw_fastq/${RUN}_2.fastq.gz ]]

mkdir -p subset_bam read_ids subset_fastq qc/subset

exec 9>"logs/subset_${SAMPLE}.lock"
flock -n 9

TMP=$(mktemp -d "subset_fastq/.${SAMPLE}.XXXXXX")

trap 'rc=$?; if (( rc == 0 )); then rm -rf -- "$TMP"; else echo "Failed; temporary files: $TMP" >&2; fi' EXIT

# Select primary mapped alignments; keep duplicate flags
samtools view -@ 3 -b -M \
    -L regions/targets.padded.bed \
    -F 0x904 \
    -o "$TMP/region.bam" "$BAM"

samtools quickcheck -v "$TMP/region.bam"

# Extract unique read identifiers
samtools view "$TMP/region.bam" \
    | cut -f1 \
    | LC_ALL=C sort -u > "$TMP/read_ids.txt"

[[ -s "$TMP/read_ids.txt" ]]

echo "Sample: $SAMPLE | Run: $RUN"
echo "Selected pairs: $(wc -l < "$TMP/read_ids.txt")"
echo "Duplicate alignments: $(samtools view -c -f 0x400 "$TMP/region.bam")"

# Recover both mates from the deposited FASTQ files
for MATE in 1 2; do

    seqkit grep -j 4 \
        -f "$TMP/read_ids.txt" \
        "raw_fastq/${RUN}_${MATE}.fastq.gz" \
        -o "$TMP/${SAMPLE}_R${MATE}.fastq.gz"

    seqkit seq -j 4 -n -i \
        "$TMP/${SAMPLE}_R${MATE}.fastq.gz" \
        > "$TMP/R${MATE}.ids"

done

# Require identical mate order
cmp -s "$TMP/R1.ids" "$TMP/R2.ids" || {
    echo "Mate ID/order mismatch" >&2
    exit 1
}

# Require exactly the requested identifiers
LC_ALL=C sort "$TMP/R1.ids" > "$TMP/recovered.ids"

cmp -s "$TMP/read_ids.txt" "$TMP/recovered.ids" || {
    echo "Missing or repeated FASTQ IDs" >&2
    exit 1
}

# Generate FASTQ statistics
seqkit stats -j 4 -a -T \
    "$TMP/${SAMPLE}_R1.fastq.gz" \
    "$TMP/${SAMPLE}_R2.fastq.gz" > "$TMP/stats.tsv"

# Finalise validated outputs
mv "$TMP/region.bam" "subset_bam/${SAMPLE}.bam"
mv "$TMP/read_ids.txt" "read_ids/${SAMPLE}.txt"

mv "$TMP/${SAMPLE}_R1.fastq.gz" \
   "$TMP/${SAMPLE}_R2.fastq.gz" subset_fastq/

mv "$TMP/stats.tsv" "qc/subset/${SAMPLE}.stats.tsv"

echo "COMPLETED: $SAMPLE | $(date)"
