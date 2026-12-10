# 03 — Explore FASTQ files

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Understand read sequences, base qualities and basic sequencing statistics.

**Software:** [GNU Bash](https://www.gnu.org/software/bash/) · [SeqKit](https://bioinf.shenwei.me/seqkit/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Inspect the first two reads

**Why?** `zcat` streams decompressed text; `|` passes it to `head`, which displays the first eight lines. A standard four-line FASTQ record contains identifier (`@`), sequence, separator (`+`) and base qualities.

```bash
zcat "$R1" | head -n 8
zcat "$R2" | head -n 8
```

**Expected result:** Compare the identifiers in the two files; matching reads belong to the same pair.

## Action 2 — Count and summarise reads

**Why?** Count lines and divide by four for these four-line records, then use SeqKit for detailed statistics.

```bash
zcat "$R1" | wc -l
zcat "$R1" | awk 'END {print NR/4}'
seqkit stats -a "$R1" "$R2"
```

**Expected result:** Both files should contain 318,552 reads in the example. Inspect `num_seqs`, `sum_len`, `avg_len`, `min_len`, `max_len`, `Q20(%)`, `Q30(%)` and `GC(%)`.

## Action 3 — Create output directories

**Why?** Keep input files and analysis outputs separate. `mkdir -p` creates missing parent directories and is safe if they already exist.

```bash
mkdir -p results/qc/raw \
         results/qc/trimmed \
         results/trimmed \
         results/alignment \
         results/variants
tree -L 3 results/
```

## Notes and interpretation

Phred score: Q = −10 log10(P_error). Q20 corresponds to 1% estimated error probability; Q30 to 0.1%; Q40 to 0.01%. In Phred+33 FASTQ, `5`, `?` and `I` encode Q20, Q30 and Q40 respectively. Question: why does a quality character correspond to each nucleotide?

---

[← Previous module](../02_data_download/README.md) | [Tutorial index](../README.md) | [Next module →](../04_quality_control/README.md)
