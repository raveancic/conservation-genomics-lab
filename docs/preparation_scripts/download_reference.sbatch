#!/bin/bash
#SBATCH --job-name=goat_reference
#SBATCH --partition=cpuq
#SBATCH --time=06:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4000M
#SBATCH --chdir=/group/soranzo/alessandro.raveane/conservation-genomics-lab
#SBATCH --output=logs/%x_%j.log

set -eo pipefail

module load samtools/1.18

set -u

URL="ftp://ftp.ebi.ac.uk/pub/databases/nextgen/resources/reference_assemblies/goat.chir1_0.GCA_000317765_1.fasta.gz"

REF="reference/goat.chir1_0.GCA_000317765_1.fasta"

echo "Started: $(date)"

# Download reference
wget -c \
    --tries=20 \
    --waitretry=30 \
    --timeout=120 \
    -O "${REF}.gz" \
    "$URL"

# Decompress reference
gzip -dc "${REF}.gz" > "${REF}.part"
mv "${REF}.part" "$REF"

# Build FASTA index
samtools faidx "$REF"

# Generate sequence dictionary with MD5 checksums
samtools dict "$REF" > "${REF}.dict"

echo "Completed: $(date)"
