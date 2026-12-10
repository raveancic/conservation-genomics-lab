# 06 — Read alignment with BWA

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Align paired-end reads to the reference and inspect the SAM/BAM formats.

**Software:** [BWA](https://github.com/lh3/bwa) · [SAMtools](https://www.htslib.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Index the reference

**Why?** BWA creates an index for efficient sequence matching; the FASTA index enables direct access to reference intervals. These are different types of index.

```bash
time bwa index "$REF"
samtools faidx "$REF"
ll data/reference/
```

**Expected result:** FASTA, FAI and BWA index files (`.amb`, `.ann`, `.bwt`, `.pac`, `.sa`).

## Action 2 — Align paired-end reads

**Why?** BWA MEM uses sequence similarity and pairing information to infer the most plausible alignments. `-t` specifies threads; `-R` defines the read group (ID, sample SM and platform PL); `>` redirects the SAM output to a file. BWA requires literal backslash-t sequences in the read group argument.

```bash
time bwa mem \
    -t "$THREADS" \
    -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
    "$REF" \
    results/trimmed/${SAMPLE}_R1.trimmed.fastq.gz \
    results/trimmed/${SAMPLE}_R2.trimmed.fastq.gz \
    > results/alignment/${SAMPLE}.sam
```

**Expected result:** In the pilot, alignment took about 37 seconds. BWA estimated an average FR template length of about 348 bp, larger than the combined nominal read lengths (~200 bp).

## Action 3 — Explore the SAM file

**Why?** The header describes the reference and sample; the alignment records contain read names, flags, reference names, positions (1-based), MAPQ, CIGAR, mate information, sequence and base qualities.

```bash
samtools view -H results/alignment/${SAMPLE}.sam
samtools view -H results/alignment/${SAMPLE}.sam | grep '^@RG'
samtools view results/alignment/${SAMPLE}.sam | head -n 5
```

**Expected result:** The read group should include `ID:IRCA-F2-5026`, `SM:IRCA-F2-5026` and `PL:ILLUMINA`.

## Action 4 — Convert SAM to BAM

**Why?** BAM encodes alignment records in a compressed binary format. It preserves the alignment information while reducing storage requirements.

```bash
time samtools view -b \
    -o results/alignment/${SAMPLE}.bam \
    results/alignment/${SAMPLE}.sam
ll results/alignment/
```

**Expected result:** Pilot: SAM ~205 MiB, BAM ~67 MiB.

## Notes and interpretation

MAPQ estimates confidence in the mapping position; base quality estimates confidence in the nucleotide call. The reference is reduced, so alternative mapping locations outside its segments are unavailable. Mapping confidence is conditional on this reference.

---

[← Previous module](../05_read_trimming/README.md) | [Tutorial index](../README.md) | [Next module →](../07_bam_processing/README.md)
