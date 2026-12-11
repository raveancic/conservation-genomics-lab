# 08 — Alignment statistics and coverage

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

## 1. Alignment statistics

We use [SAMtools](https://www.htslib.org/) to assess
alignments generated in the previous modules.
The input is the coordinate-sorted, duplicate-marked
BAM file and its index.

```bash
# Check the final BAM and its index
ll results/alignment/${SAMPLE}.marked.bam*
```

If the `SAMPLE` variable is not defined, refer to
[module 02](../02_data_download/README.md).

The `flagstat` command examines all BAM records
and classifies them according to their FLAG bits.

```bash
# Summarise alignment flags
samtools flagstat results/alignment/${SAMPLE}.marked.bam
```

<details>
<summary>Full output — SAMtools flagstat (IRCA-F2-5026)</summary>

```text
637996 + 0 in total (QC-passed reads + QC-failed reads)
637046 + 0 primary
0 + 0 secondary
950 + 0 supplementary
29332 + 0 duplicates
29332 + 0 primary duplicates
623662 + 0 mapped (97.75% : N/A)
622712 + 0 primary mapped (97.75% : N/A)
637046 + 0 paired in sequencing
318523 + 0 read1
318523 + 0 read2
578170 + 0 properly paired (90.76% : N/A)
608590 + 0 with itself and mate mapped
14122 + 0 singletons (2.22% : N/A)
28972 + 0 with mate mapped to a different chr
19935 + 0 with mate mapped to a different chr (mapQ>=5)
```

</details>

### Interpret alignment statistics

| Category | Count | Description |
| --- | ---: | --- |
| in total | 637,996 | All records in the BAM |
| primary | 637,046 | Primary records, including unmapped reads |
| secondary | 0 | Alternative secondary alignments |
| supplementary | 950 | Supplementary alignments of portions of reads |
| duplicates | 29,332 | Records marked as duplicates |
| primary duplicates | 29,332 | Primary records marked as duplicates |
| mapped | 623,662 | Mapped records (97.75%) |
| primary mapped | 622,712 | Mapped primary records (97.75%) |
| paired in sequencing | 637,046 | Records from paired-end sequencing |
| read1 | 318,523 | R1 records in the paired category |
| read2 | 318,523 | R2 records in the paired category |
| properly paired | 578,170 | Mapped records with the proper-pair flag (90.76%) |
| with itself and mate mapped | 608,590 | Records for which both reads are mapped |
| singletons | 14,122 | Mapped reads with an unmapped mate |
| with mate mapped to a different chr | 28,972 | Records with a mate on another reference sequence |
| with mate mapped to a different chr (mapQ>=5) | 19,935 | As above, with record MAPQ ≥ 5 |

Each row distinguishes QC-passed and QC-failed records
according to FLAG `0x200`, not the FastQC results.
All records in this BAM are QC-passed according to FLAG.
`N/A` indicates that the percentage for QC-failed records
is undefined because its denominator is zero.

The 637,046 primary records correspond to the 318,523 read
pairs retained after fastp (module 05).
The 950 supplementary records explain why the total number
of BAM records exceeds the number of reads in the FASTQ files.

```text
637046 + 950 = 637996
```

The percentage of mapped primary records is:

```text
(622712 / 637046) × 100 = 97.75%
```

The 90.76% properly paired value indicates that pairing
is consistent with the aligner's criteria. It is not
independent proof of correct alignment.

The 29,332 duplicate records represent approximately 4.60%
of all records and remain present in the BAM.

## 2. Statistics by reference sequence

The `idxstats` command uses information from the BAM index
to summarise alignments by reference sequence.

```bash
# Summarise alignments by reference sequence
samtools idxstats results/alignment/${SAMPLE}.marked.bam
```

The output contains four columns, without a header:

| Column | Description |
| --- | --- |
| 1 | Reference sequence name |
| 2 | Sequence length (bp) |
| 3 | Number of mapped records |
| 4 | Number of unmapped records |

<details>
<summary>Full output — SAMtools idxstats (IRCA-F2-5026)</summary>

```text
chr1_region2    102000  14085   198
chr2_region1    102000  13176   100
chr3_region1    102000  12175   162
chr3_region2    102000  13543   171
chr4_region1    102000  14801   216
chr4_region2    102000  13618   154
chr5_region1    102000  98396   8189
chr5_region2    102000  20170   136
chr6_region1    102000  13702   135
chr6_region2    102000  12979   95
chr7_region2    102000  14436   172
chr8_region1    102000  13370   155
chr8_region2    102000  13316   124
chr9_region2    102000  13793   164
chr10_region1   102000  13699   141
chr10_region2   102000  12980   101
chr11_region1   102000  14180   156
chr11_region2   102000  22535   364
chr12_region1   102000  14285   162
chr13_region1   102000  13997   122
chr13_region2   102000  14784   169
chr14_region1   102000  12259   131
chr14_region2   102000  12990   111
chr16_region1   102000  12897   124
chr16_region2   102000  13278   157
chr17_region1   102000  12871   159
chr19_region1   102000  12219   118
chr19_region2   102000  13518   151
chr20_region1   102000  13817   150
chr22_region1   102000  13295   168
chr22_region2   102000  13750   201
chr24_region2   102000  13159   137
chr25_region1   102000  12205   206
chr25_region2   102000  12755   147
chr26_region1   102000  13739   138
chr26_region2   102000  12356   149
chr27_region1   102000  15470   178
chr28_region1   102000  13118   143
chr28_region2   102000  11946   168
*       0       0       212
```

</details>

The output contains 39 segments of 102,000 bp each,
plus the final `*` row.

### Interpret alignment statistics by reference sequence

For example, `chr1_region2` contains 14,085 mapped records
and 198 unmapped records associated with this sequence.
An unmapped record may have RNAME and POS assigned from
the position of its mapped mate, as observed in module 07.
This does not make it contribute to coverage.

The row `*  0  0  212` indicates 212 unmapped records
without an assigned reference sequence. It is not an
additional chromosome or segment.

Summing columns 3 and 4 across all output rows,
including `*`, gives:

```text
Mapped:     623662
Unmapped:    14334
Total:      637996
```

These values, calculated from the `idxstats` output,
agree with the `flagstat` counts (637,996 total records
minus 623,662 mapped records = 14,334 unmapped records).

`idxstats` counts records, not independent molecules:
it includes duplicates and supplementary alignments without
applying the quality filters used for coverage estimation.

In our dataset, each reference sequence represents a segment
extracted from the original genome. A mate on a different
reference sequence does not necessarily imply a different
biological chromosome.

A first interesting result is `chr5_region1`, with 98,396
mapped and 8,189 associated unmapped records. Most other
segments of the same length contain approximately
12,000–15,000 mapped records. In the following section,
we examine whether this difference is also reflected in
coverage depth.

## 3. Calculate coverage

Coverage describes how extensively and how deeply
the reference sequences are represented by sequencing reads.

- **Depth:** number of aligned read bases covering a specific
  position. Mean depth also includes positions with zero coverage.
- **Breadth:** percentage of reference positions covered by at
  least one base passing the applied filters.

```bash
# Calculate coverage using mapping and base quality filters
samtools coverage -q 20 -Q 20 \
    results/alignment/${SAMPLE}.marked.bam \
    > results/alignment/${SAMPLE}.coverage.tsv

# Display the coverage table
column -t -s $'\t' results/alignment/${SAMPLE}.coverage.tsv
```

| Option | Description |
| --- | --- |
| `-q 20` | Minimum mapping quality: MAPQ ≥ 20 |
| `-Q 20` | Minimum base quality: Phred ≥ 20 |
| `>` | Saves the output to a TSV file |
| `column -t -s $'\t'` | Aligns columns in the tab-delimited file |

By default, `samtools coverage` excludes unmapped,
secondary, QC-failed and duplicate records.
Supplementary records are not automatically excluded.
These filters do not modify the original BAM.

<details>
<summary>Full output — SAMtools coverage (IRCA-F2-5026)</summary>

```text
#rname         startpos  endpos  numreads  covbases  coverage  meandepth  meanbaseq  meanmapq
chr1_region2   1         102000  13028     99901     97.9422   12.2888    36.8       58.8
chr2_region1   1         102000  12756     101916    99.9176   12.1487    37         59.9
chr3_region1   1         102000  11728     100511    98.5402   10.9675    36.4       59.9
chr3_region2   1         102000  12421     98542     96.6098   11.7161    36.8       58.3
chr4_region1   1         102000  13389     98595     96.6618   12.598     36.7       57.8
chr4_region2   1         102000  12289     98404     96.4745   11.7018    37.3       58.7
chr5_region1   1         102000  84272     94478     92.6255   79.8496    37.3       59.8
chr5_region2   1         102000  19203     100439    98.4696   18.3379    37.2       59.4
chr6_region1   1         102000  12769     98184     96.2588   12.1801    37.3       59
chr6_region2   1         102000  12310     98327     96.399    11.7378    37.2       59.5
chr7_region2   1         102000  13258     98893     96.9539   12.5932    37.2       58.9
chr8_region1   1         102000  12424     98107     96.1833   11.8018    37.2       58.9
chr8_region2   1         102000  12280     98826     96.8882   11.5805    36.8       59
chr9_region2   1         102000  12812     99077     97.1343   12.1422    37         58.9
chr10_region1  1         102000  12502     97712     95.7961   11.8696    37         58.8
chr10_region2  1         102000  12415     101548    99.5569   11.7528    36.9       59.7
chr11_region1  1         102000  13095     99509     97.5578   12.4856    37.2       58.8
chr11_region2  1         102000  20503     98850     96.9118   19.4329    37.2       57.5
chr12_region1  1         102000  13275     96761     94.8637   12.5715    36.9       58.6
chr13_region1  1         102000  13266     100201    98.2363   12.5957    37.1       59.3
chr13_region2  1         102000  13444     98597     96.6637   12.5887    36.7       57.2
chr14_region1  1         102000  11801     100659    98.6853   10.9945    36.2       59.8
chr14_region2  1         102000  12287     98139     96.2147   11.6456    37.1       59.5
chr16_region1  1         102000  12065     97646     95.7314   11.476     37.2       59.3
chr16_region2  1         102000  12438     99918     97.9588   11.7842    37         59.3
chr17_region1  1         102000  12134     95990     94.1078   11.4711    36.9       59.2
chr19_region1  1         102000  11709     101027    99.0461   10.9973    36.5       59.8
chr19_region2  1         102000  12666     96932     95.0314   12.0347    37.2       59.1
chr20_region1  1         102000  13032     100893    98.9147   12.3885    37.1       59.1
chr22_region1  1         102000  12191     97033     95.1304   11.3907    36.5       58.5
chr22_region2  1         102000  12700     99824     97.8667   12.1015    37.2       59.2
chr24_region2  1         102000  12432     100135    98.1716   11.6561    36.5       59.6
chr25_region1  1         102000  11510     100406    98.4373   10.6683    36.3       59.3
chr25_region2  1         102000  12194     101015    99.0343   11.4951    36.8       59.5
chr26_region1  1         102000  12999     100819    98.8422   12.3978    37.1       59.4
chr26_region2  1         102000  11660     98034     96.1118   10.9209    36.5       59.3
chr27_region1  1         102000  14300     99135     97.1912   13.4868    37         58
chr28_region1  1         102000  12211     97579     95.6657   11.6024    37.1       59
chr28_region2  1         102000  11471     98044     96.1216   10.6446    36.2       59.6
```

</details>

```bash
# Check the output file and the number of lines
ll results/alignment/${SAMPLE}.coverage.tsv
wc -l results/alignment/${SAMPLE}.coverage.tsv
```

The file should contain 40 lines: 39 segments and one header.

### Interpret the output columns

| Column | Description |
| --- | --- |
| `#rname` | Reference sequence name |
| `startpos`, `endpos` | Start and end coordinates (1-based inclusive) |
| `numreads` | Number of aligned records passing read-level filters |
| `covbases` | Number of positions covered by at least one valid base |
| `coverage` | Percentage of covered positions |
| `meandepth` | Mean depth, including uncovered positions |
| `meanbaseq` | Mean quality of bases considered |
| `meanmapq` | Mean mapping quality of selected reads |

## 4. Interpret genomic coverage

Consider selected regions from our dataset:

| Region | Covered bases | Breadth (%) | Mean depth (×) |
| --- | ---: | ---: | ---: |
| `chr1_region2` | 99,901 | 97.94 | 12.29 |
| `chr2_region1` | 101,916 | 99.92 | 12.15 |
| `chr5_region1` | 94,478 | 92.63 | 79.85 |
| `chr5_region2` | 100,439 | 98.47 | 18.34 |
| `chr11_region2` | 98,850 | 96.91 | 19.43 |

For `chr1_region2`, breadth is calculated by dividing
the number of covered bases by the length of the region:

```text
(99901 / 102000) × 100 = 97.9422%
```

Mean depth is 12.2888×, or approximately 12 aligned read
bases per position, including positions without coverage.

### Compare idxstats and coverage

| Region | Mapped records (idxstats) | Selected records (coverage) |
| --- | ---: | ---: |
| `chr1_region2` | 14,085 | 13,028 |
| `chr2_region1` | 13,176 | 12,756 |
| `chr5_region1` | 98,396 | 84,272 |
| `chr5_region2` | 20,170 | 19,203 |
| `chr11_region2` | 22,535 | 20,503 |

The number of records in `numreads` is lower than the count
reported by `idxstats` because alignment-level filters
(MAPQ and FLAG) are applied. The base quality filter instead
affects the contribution of individual bases to coverage.
The difference between these counts therefore does not
measure duplicate records alone.

### Regions with unusual coverage

Most segments have a mean depth of approximately 11–13×
and a breadth above 95%.
`chr5_region1` shows unusually high depth (approximately 80×),
but lower breadth than many other segments. High depth does not
necessarily imply uniform coverage across the entire region.

High depth may reflect repetitive sequences, copy number
variation or alignment artefacts, including those resulting
from the use of a reduced reference. These statistics alone
cannot establish the cause.
A mean MAPQ of 59.8 in `chr5_region1` does not rule out
artefacts: MAPQ also depends on the alternative sequences
present in the reference used. We cannot conclude that
this region contains a copy number variant.

Coverage is calculated across all 39 complete 102,000 bp
segments, including 1,000 bp of padding at each end.
In the next module, variant calling will be restricted
to the 100,000 bp core intervals.

SAMtools documentation: [flagstat](https://www.htslib.org/doc/samtools-flagstat.html), [idxstats](https://www.htslib.org/doc/samtools-idxstats.html), [coverage](https://www.htslib.org/doc/samtools-coverage.html).

---

[← 07 — BAM processing](../07_bam_processing/README.md) | [Tutorial index](../README.md) | [09 — Variant calling →](../09_variant_calling/README.md)
