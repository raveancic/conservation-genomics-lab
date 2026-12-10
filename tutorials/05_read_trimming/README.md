# 05 — Read trimming and comparative quality control

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Process paired-end reads and compare quality before and after treatment.

**Software:** [fastp](https://github.com/OpenGene/fastp) · [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) · [SeqKit](https://bioinf.shenwei.me/seqkit/) · [MultiQC](https://multiqc.info/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Run fastp

**Why?** Remove residual adapters and filter reads using the default quality and length criteria. `--detect_adapter_for_pe` enables paired-end adapter detection. Keep R1 and R2 paired; this command does not merge them.

```bash
time fastp \
    --in1 "$R1" \
    --in2 "$R2" \
    --out1 results/trimmed/${SAMPLE}_R1.trimmed.fastq.gz \
    --out2 results/trimmed/${SAMPLE}_R2.trimmed.fastq.gz \
    --detect_adapter_for_pe \
    --thread "$THREADS" \
    --html results/qc/trimmed/${SAMPLE}.fastp.html \
    --json results/qc/trimmed/${SAMPLE}.fastp.json
```

**Expected result:** Two processed FASTQs, an HTML report and a JSON report.

## Action 2 — Compare sequence statistics

**Why?** Measure the effect of processing on read count, length and quality.

```bash
seqkit stats -a \
    "$R1" "$R2" \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
```

**Expected result:** Compare the four rows. The pilot retained 318,523 read pairs (as confirmed by the alignment statistics).

## Action 3 — Run FastQC again

**Why?** Re-evaluate the processed reads independently using the same QC tool.

```bash
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/trimmed \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
ll results/qc/trimmed/
```

## Action 4 — Aggregate reports with MultiQC

**Why?** MultiQC collects FastQC and fastp reports. `--dirs --dirs-depth 1` prefixes sample names with the directory to avoid mixing the raw and trimmed reports; `--force` replaces an earlier MultiQC report.

```bash
time multiqc \
    results/qc/raw \
    results/qc/trimmed \
    --dirs \
    --dirs-depth 1 \
    --force \
    -o results/qc/multiqc
column -t -s $'\t' results/qc/multiqc/multiqc_data/multiqc_sources.txt
```

**Expected result:** Four FastQC sources and one fastp source. Refresh the browser from module 04 and open `multiqc/multiqc_report.html`.

## Notes and interpretation

Questions: How many reads were removed? Did the quality or adapter content improve? A successful trimming run does not necessarily mean large changes were needed.

---

[← Previous module](../04_quality_control/README.md) | [Tutorial index](../README.md) | [Next module →](../06_read_alignment/README.md)
