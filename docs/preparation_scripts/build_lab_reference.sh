#!/usr/bin/env bash
set -euo pipefail

REF=reference/goat.chir1_0.GCA_000317765_1.fasta

# Select windows with <=5% ambiguous reference bases
awk 'NR == FNR {
    if (FNR > 1 && $4 <= 5) keep[$1] = 1
    next
}
(($1 ":" ($2+1) "-" $3) in keep)' \
    regions/candidates.sequence_stats.tsv \
    regions/candidates.bed > regions/targets.bed

[[ $(wc -l < regions/targets.bed) -eq 39 ]]

# Add 1-kb flanking regions
awk 'BEGIN {OFS="\t"} {print $1,$2-1000,$3+1000,$4}' \
    regions/targets.bed > regions/targets.padded.bed

awk '{print $1":"($2+1)"-"$3}' \
    regions/targets.padded.bed > regions/targets.padded.regions.txt

# Extract reference sequences and rename contigs
samtools faidx -r regions/targets.padded.regions.txt "$REF" \
    | awk 'NR == FNR {
        id[$1 ":" ($2+1) "-" $3] = $4
        next
    }
    /^>/ {
        key = substr($1,2)
        if (!(key in id)) exit 1
        print ">" id[key]
        n++
        next
    }
    {print}
    END {if (n != 39) exit 1}' \
    regions/targets.padded.bed - > reference/goat.lab.fasta.part

mv reference/goat.lab.fasta.part reference/goat.lab.fasta

samtools faidx reference/goat.lab.fasta

# Core intervals in the reduced reference coordinate system
awk 'BEGIN {OFS="\t"} {print $4,1000,101000}' \
    regions/targets.bed > regions/targets.core.lab.bed

# Validate the reduced reference
awk '$2 != 102000 {bad=1} {sum+=$2}
END {
    print NR " contigs, " sum " bp"
    if (bad || NR != 39 || sum != 3978000) exit 1
}' reference/goat.lab.fasta.fai
