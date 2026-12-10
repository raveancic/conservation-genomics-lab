# 08 — Alignment statistics and coverage

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Evaluate mapping, pairing, duplicates, sequencing depth and breadth of coverage.

**Software:** [SAMtools](https://www.htslib.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Inspect alignment statistics

**Why?** flagstat counts records in different flag categories. Primary alignments represent the main alignment record per read; supplementary alignments describe additional segments. Proper pairing is defined by the aligner, not independent proof of correct mapping.

```bash
samtools flagstat results/alignment/${SAMPLE}.marked.bam
samtools idxstats results/alignment/${SAMPLE}.marked.bam
```

**Expected result:** Pilot: 637,046 primary records, 97.75% primary mapped, 90.76% properly paired, 29,332 primary duplicates (~4.60%). idxstats reports mapped and unmapped records per reference sequence.

## Action 2 — Calculate coverage

**Why?** `samtools coverage` reports the number of covered bases, percentage covered and mean depth per reference segment. `-q 20` sets minimum mapping quality and `-Q 20` minimum base quality; duplicates are excluded by default.

```bash
samtools coverage -q 20 -Q 20 \
    results/alignment/${SAMPLE}.marked.bam \
    > results/alignment/${SAMPLE}.coverage.tsv
column -t -s $'\t' results/alignment/${SAMPLE}.coverage.tsv
```

**Expected result:** 39 rows (plus header). Most segments in the pilot have mean depth ~11–13× and breadth above 95%; `chr5_region1` has unusually high depth (~80×).

## Notes and interpretation

Depth is the mean number of read bases covering a reference position, including zero-depth positions in the average. Breadth is the fraction of positions covered by at least one qualifying base. High depth can reflect repeated sequences, copy number or mapping artifacts. These statistics include the padded reference; variant calling uses only core intervals. A mate on a different reference segment does not necessarily mean a different biological chromosome.

---

[← Previous module](../07_bam_processing/README.md) | [Tutorial index](../README.md) | [Next module →](../09_variant_calling/README.md)
