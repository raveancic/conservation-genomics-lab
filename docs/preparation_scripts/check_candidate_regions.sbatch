#!/bin/bash
#SBATCH --job-name=goat_regions
#SBATCH --partition=cpuq
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2000M
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%j.log

set -eo pipefail

module load samtools/1.18

set -u

BAM="bam/IRCA-F2-5026.CHIR1_0.bwa-mem.low_coverage.20130824.bam"

OUT="regions/IRCA-F2-5026.candidates.coverage.tsv"

printf 'chrom\tstart\tend\tnumreads\tcovbases\tcoverage\tmeandepth\tmeanbaseq\tmeanmapq\n' > "${OUT}.part"

while IFS= read -r region; do

    samtools coverage \
        -H \
        -q 20 \
        -Q 20 \
        --ff UNMAP,SECONDARY,QCFAIL,DUP,SUPPLEMENTARY \
        -r "$region" \
        "$BAM"

done < regions/candidates.regions.txt >> "${OUT}.part"

mv "${OUT}.part" "$OUT"

echo "Completed: $(date)"
