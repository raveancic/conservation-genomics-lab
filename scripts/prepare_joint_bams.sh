#!/usr/bin/env bash
set -euo pipefail

THREADS=${THREADS:-2}
BASE_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/dataset-v1.0
REF=data/reference/goat.lab.fasta
META=data/metadata/goats/lab_samples.tsv
MANIFEST=data/metadata/goats/SHA256SUMS
OUT=results/joint

[[ -s "$META" && -s "$MANIFEST" ]] || {
    echo 'Run this script from the repository root.' >&2
    exit 1
}
for tool in curl sha256sum fastp bwa samtools; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done

# Download only missing release assets and verify all checksums.
while read -r hash path; do
    path=${path#\*}
    [[ -n "$path" ]] || continue
    if [[ ! -s "$path" ]]; then
        mkdir -p "$(dirname "$path")"
        curl -fL --retry 3 "$BASE_URL/$(basename "$path")" -o "$path.part"
        mv -- "$path.part" "$path"
    fi
done < "$MANIFEST"
sha256sum -c "$MANIFEST"

# Build the BWA index if any component is missing.
for ext in amb ann bwt pac sa; do
    if [[ ! -s "$REF.$ext" ]]; then
        bwa index "$REF"
        break
    fi
done

mkdir -p "$OUT/bam" "$OUT/qc" "$OUT/logs"
mapfile -t samples < <(awk 'NR > 1 && NF {print $1}' "$META")
[[ ${#samples[@]} -eq 12 && $(printf '%s\n' "${samples[@]}" | sort -u | wc -l) -eq 12 ]] || {
    echo 'Expected 12 unique sample identifiers.' >&2
    exit 1
}

check_bam() {
    local bam=$1 sample=$2
    samtools quickcheck -v "$bam" || return 1
    # Check the sample ID and the declared coordinate sorting order.
    samtools view -H "$bam" | awk -F '\t' -v s="$sample" '
        $1=="@HD" {for(i=2;i<=NF;i++) if($i=="SO:coordinate") sorted=1}
        $1=="@RG" {rg++; for(i=2;i<=NF;i++) if($i=="SM:" s) matched++}
        END {exit !(sorted && rg==1 && matched==1)}' || return 1
    # Verify reference sequence names, lengths and order against the FASTA index.
    diff -u <(cut -f1,2 "$REF.fai") <(samtools view -H "$bam" | awk -F '\t' '
        $1=="@SQ" {sn=ln=""; for(i=2;i<=NF;i++) {
            if($i~/^SN:/) sn=substr($i,4); if($i~/^LN:/) ln=substr($i,4)
        } print sn "\t" ln}') || return 1
}

for sample in "${samples[@]}"; do
    bam="$OUT/bam/${sample}.marked.bam"
    if [[ -e "$bam" ]]; then
        echo "Checking existing BAM: $sample"
        check_bam "$bam" "$sample"
        samtools index "$bam"
        continue
    fi

    log="$OUT/logs/${sample}.log"
    echo "Processing $sample (log: $log)"
    (
        tmp=$(mktemp -d "$OUT/.work.XXXXXX")
        trap 'rm -rf -- "$tmp"' EXIT

        fastp --in1 "data/fastq/${sample}_R1.fastq.gz" \
            --in2 "data/fastq/${sample}_R2.fastq.gz" \
            --out1 "$tmp/R1.trimmed.fastq.gz" \
            --out2 "$tmp/R2.trimmed.fastq.gz" \
            --detect_adapter_for_pe --thread "$THREADS" \
            --html "$OUT/qc/${sample}.fastp.html" \
            --json "$OUT/qc/${sample}.fastp.json"

        bwa mem -t "$THREADS" \
            -R "@RG\tID:${sample}\tSM:${sample}\tPL:ILLUMINA" \
            "$REF" "$tmp/R1.trimmed.fastq.gz" "$tmp/R2.trimmed.fastq.gz" \
            > "$tmp/alignment.sam"
        samtools view -b -o "$tmp/alignment.bam" "$tmp/alignment.sam"
        samtools sort -n -o "$tmp/namesort.bam" "$tmp/alignment.bam"
        samtools fixmate -m "$tmp/namesort.bam" "$tmp/fixmate.bam"
        samtools sort -o "$tmp/sorted.bam" "$tmp/fixmate.bam"
        samtools markdup -s "$tmp/sorted.bam" "$tmp/marked.bam"
        check_bam "$tmp/marked.bam" "$sample"
        samtools index "$tmp/marked.bam"
        mv -- "$tmp/marked.bam" "$bam"
        mv -- "$tmp/marked.bam.bai" "$bam.bai"
    ) > "$log" 2>&1
    echo "Completed $sample"
done

# List exactly the 12 expected BAMs, in metadata order.
printf "$OUT/bam/%s.marked.bam\n" "${samples[@]}" > "$OUT/bamlist.txt"
samtools quickcheck -v "$OUT"/bam/*.marked.bam
wc -l "$OUT/bamlist.txt"
du -sh "$OUT/bam"
