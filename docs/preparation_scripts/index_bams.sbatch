#!/bin/bash
#SBATCH --job-name=index_goat_bam
#SBATCH --partition=cpuq
#SBATCH --time=04:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=3
#SBATCH --mem=4000M
#SBATCH --array=1-12%3
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%A_%a.log

set -eo pipefail

module load samtools/1.18

set -u

LINE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" metadata/selected_bams.tsv)

IFS=$'\t' read -r SAMPLE URL BYTES MD5 <<< "$LINE"

BAM="bam/${URL##*/}"

echo "Sample: $SAMPLE"
echo "BAM: $BAM"
echo "Started: $(date)"

# Check input integrity
[[ -s "$BAM" ]]
[[ $(stat -c %s "$BAM") -eq "$BYTES" ]]

samtools quickcheck -v "$BAM"

# Skip existing indexes
if [[ -s "${BAM}.bai" ]]; then
    echo "Index already exists"
    samtools idxstats "$BAM" > "metadata/${SAMPLE}.idxstats.tsv"
    exit 0
fi

# Generate index
samtools index -b -@ 2 "$BAM" "${BAM}.bai.part"

mv "${BAM}.bai.part" "${BAM}.bai"

samtools idxstats "$BAM" > "metadata/${SAMPLE}.idxstats.tsv"

echo "COMPLETED: $SAMPLE | $(date)"
