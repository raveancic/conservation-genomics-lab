#!/usr/bin/env bash
set -euo pipefail

mkdir -p metadata/ena

while IFS=$'\t' read -r SAMPLE RUN; do

    echo "Retrieving metadata: $SAMPLE $RUN"

    curl -fsSLG \
        --retry 5 \
        --connect-timeout 15 \
        --max-time 120 \
        "https://www.ebi.ac.uk/ena/portal/api/search" \
        --data-urlencode 'result=read_run' \
        --data-urlencode "query=run_accession=\"$RUN\"" \
        --data-urlencode 'fields=run_accession,sample_accession,library_layout,fastq_ftp,fastq_bytes,fastq_md5' \
        --data-urlencode 'format=tsv' \
        -o "metadata/ena/${RUN}.tsv.part"

    # Require exactly one record
    [[ $(wc -l < "metadata/ena/${RUN}.tsv.part") -eq 2 ]]

    mv "metadata/ena/${RUN}.tsv.part" \
       "metadata/ena/${RUN}.tsv"

    sleep 1

done < <(awk 'NR > 1 {print $1 "\t" $2}' metadata/bam_read_groups.tsv)

echo "Metadata retrieval completed."
