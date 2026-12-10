#!/bin/bash
#SBATCH --job-name=download_goat_bam
#SBATCH --partition=cpuq
#SBATCH --time=12:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2000M
#SBATCH --array=1-12%3
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%A_%a.log

set -eo pipefail

module load samtools/1.18

set -u

# Read sample information
line=$(sed -n "${SLURM_ARRAY_TASK_ID}p" metadata/selected_bams.tsv)

IFS=$'\t' read -r sample url bytes md5 <<< "$line"

# Validate manifest entry
[[ -n "$sample" && "$url" == ftp://* && "$bytes" =~ ^[0-9]+$ && "$md5" =~ ^[[:xdigit:]]{32}$ ]]

echo "Running on $(hostname)"
echo "Started: $(date)"
echo "========================"
echo "Sample: $sample"
echo "URL: $url"
echo "Expected bytes: $bytes"

# Download and validate BAM
bash scripts/download_one_bam.sh "$sample" "$url" "$bytes" "$md5"

echo "========================"
echo "Completed: $(date)"
