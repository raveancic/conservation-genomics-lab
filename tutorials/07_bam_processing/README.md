# 07 — BAM processing: sorting, mates and duplicates

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Prepare a coordinate-sorted, duplicate-marked and indexed BAM for downstream analysis.

**Software:** [SAMtools](https://www.htslib.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Sort by read name

**Why?** Group records with the same query name so that R1 and R2 from the same fragment can be examined together. `-n` selects natural query-name sorting.

```bash
time samtools sort -n \
    -o results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.bam
```

## Action 2 — Update mate information

**Why?** `fixmate` updates mate coordinates, template length and mate-related flags, and supplies mate CIGAR information. `-m` adds mate scores (`ms`) used by markdup. It does not realign reads or correct nucleotide sequences.

```bash
time samtools fixmate -m \
    results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.fixmate.bam
```

## Action 3 — Sort by genomic coordinate

**Why?** Coordinate sorting groups alignments by reference sequence and position, not by read name. This is required for markdup and indexing.

```bash
time samtools sort \
    -o results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.fixmate.bam
```

## Action 4 — Mark potential duplicates

**Why?** Reads with matching fragment-end coordinates and orientation may derive from copies of the same original molecule. markdup uses alignment and mate information and base-quality scores to select a representative. `-s` prints statistics; without `-r`, duplicates remain in the BAM with flag 0x400.

```bash
time samtools markdup -s \
    results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.marked.bam
```

**Expected result:** Pilot: 29,332 primary alignment records marked as duplicates; this is a count of records, not pairs.

## Action 5 — Index and check the final BAM

**Why?** The BAI enables random access to genomic intervals. quickcheck verifies the header and end-of-file marker; it is not an exhaustive validation of every record.

```bash
samtools index results/alignment/${SAMPLE}.marked.bam
samtools quickcheck -v results/alignment/${SAMPLE}.marked.bam
ll results/alignment/
```

**Expected result:** A `.marked.bam` and `.marked.bam.bai`; quickcheck prints nothing if the basic check passes.

## Notes and interpretation

Question: Why is name sorting needed before fixmate but coordinate sorting needed before markdup? Keep the intermediate files for the exercise. Duplicate marking is a heuristic, not proof of PCR duplication; the deposited read names do not retain optical-coordinate information.

---

[← Previous module](../06_read_alignment/README.md) | [Tutorial index](../README.md) | [Next module →](../08_alignment_statistics/README.md)
