
# 03 — Exploring FASTQ files

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

## 1. Explore the FASTQ format

The FASTQ format contains the nucleotide sequences of reads
and the quality scores associated with each base.

```bash
zcat "$R1" | head -n 8  # Display the first two R1 reads
zcat "$R2" | head -n 8  # Display the first two R2 reads
```

`zcat` decompresses the contents of a file without modifying it,
while `head -n 8` displays only the first eight lines.
The `|` symbol (pipe) transfers the output of one command
to the input of the next command.

<details>
<summary>Output — First two R1 reads</summary>

```text
@ERR340344.123 H3:C29CYACXX:7:1101:1935:2280/1
GTTTTCTTTTTTCCTTTCACCACTGGAGAAGTTCTCTGAACGTTTCCCTCTTATCCGAGCAGCCGGAAAGAAGTGAAAGCAATCAGACAGGTACTTTCTTG
+
CBCFFFFFHHHHHHHIGIGIIJJIJJJIIJIHIIIIJJIJJGIHHEHGCHEGIIIIJJJDGGIHHFDCD@C=C;@CDDDDD?ADDCCAB?B4:>C@C@:::
@ERR340344.3666 H3:C29CYACXX:7:1101:19717:2417/1
CAAGTTCGACGCCCACCGCTGGCTGGCCCGGGGCAAGGAGGACAACGAGCTG
+
@@@FFFADFHAHHGGHBGIIB?DFBHEFG>@G6=';;?@B@1(;A?BB?=?C
```

</details>

<details>
<summary>Output — First two R2 reads</summary>

```text
@ERR340344.123 H3:C29CYACXX:7:1101:1935:2280/2
GTGAGGGCTTCCTCATGGATGAAATTATGGAACTGGATTAGATGCTCTCTAAATACCCTTACAGTTCTGAAATTTTGAGTTCAAATTTTCCCTCAAATGCA
+
@B@ADFFFHHHDH>EGGGHGIGHIGIBDGHEHIICHCBGGHEGGGIIHJGGEGIEHHGIIIGIGHJJACGI>CDGIHEHCEHEB@DCDB>@CCEB>@5;>>
@ERR340344.3666 H3:C29CYACXX:7:1101:19717:2417/2
TCCTCCCAAGAGTCCCAGGGCAAGGGCAACGCCAGCCCCAGCAAAGAGTGGTCCACGGTGGCATTTCAGCACAGCCCAGGTCAGGAGAGTCAC
+
@@BFDDDDHFFH:C4:CC??FF;HEGBDFB8@FIG;FEGEG;@@;FC@=@1.7?ECCE(;>666@>>C3@ABDC<<(9<<@@:A94<80+:AC
```

</details>

Each FASTQ record is organised into four lines:

| Line | Contents |
| --- | --- |
| 1 | Read identifier, preceded by `@` |
| 2 | Nucleotide sequence |
| 3 | Separator `+` |
| 4 | Individual base quality scores |

Comparing the identifiers in the two files shows
that R1 and R2 reads originating from the same fragment
share the same identifier and are distinguished
by the `/1` and `/2` suffixes.

## 2. Base quality: Phred score

The Phred score (Q) expresses the estimated probability
that a base was incorrectly identified during sequencing.

$$
Q = -10 \log_{10}(P_{error})
$$

| Phred score | Error probability | Estimated accuracy | Phred+33 character |
| --- | --- | --- | --- |
| Q10 | 10% | 90% | `+` |
| Q20 | 1% | 99% | `5` |
| Q30 | 0.1% | 99.9% | `?` |
| Q40 | 0.01% | 99.99% | `I` |

In FASTQ files using Phred+33 encoding,
each quality score is represented
by a single ASCII character.

The nucleotide sequence and the quality string
must therefore have the same length.

## 3. Count the reads

```bash
zcat "$R1" | wc -l                   # Count the number of lines
zcat "$R1" | awk 'END {print NR/4}'  # Calculate the number of reads
```

```text
1274208
318552
```

`wc -l` counts the number of lines, while `awk` divides
the total number of lines (`NR`) by four.

The R1 file contains **318,552 reads**.

Since these are paired-end sequencing data,
we expect the same number of reads in the R2 file.

## 4. Sequencing data statistics

[SeqKit](https://bioinf.shenwei.me/seqkit/) allows us
to explore and manipulate FASTA and FASTQ files.

```bash
seqkit stats -a "$R1" "$R2"  # Calculate detailed FASTQ statistics
```

<details>
<summary>Full output — SeqKit</summary>

```text
file                                 format  type  num_seqs     sum_len  min_len  avg_len  max_len   Q1   Q2   Q3  sum_gap  N50  N50_num  Q20(%)  Q30(%)  AvgQual  GC(%)    sum_n
data/fastq/IRCA-F2-5026_R1.fastq.gz  FASTQ   DNA    318,552  31,715,527       30     99.6      101  101  101  101        0  101  157,008   97.84    92.6    23.52  40.51  152,402
data/fastq/IRCA-F2-5026_R2.fastq.gz  FASTQ   DNA    318,552  31,415,721       30     98.6      101  101  101  101        0  101  155,524    98.2   92.62    27.39  40.71      127
```

</details>

### Main statistics

| Parameter | R1 | R2 |
| --- | ---: | ---: |
| Number of reads (`num_seqs`) | 318,552 | 318,552 |
| Total number of bases (`sum_len`) | 31,715,527 | 31,415,721 |
| Minimum length (`min_len`) | 30 bp | 30 bp |
| Average length (`avg_len`) | 99.6 bp | 98.6 bp |
| Maximum length (`max_len`) | 101 bp | 101 bp |
| Bases with quality ≥ Q20 | 97.84% | 98.20% |
| Bases with quality ≥ Q30 | 92.60% | 92.62% |
| GC content (`GC%`) | 40.51% | 40.71% |
| Number of N bases (`sum_n`) | 152,402 | 127 |

Both files contain the same number of reads,
with average read lengths close to 100 bp.

More than 92% of bases have a quality score
equal to or greater than Q30.

However, the number of undetermined bases (`N`)
differs between R1 and R2.
We will explore this during quality control.

## 5. Organise the output directories

Keep the original sequencing data separate
from the results generated during the analysis.

```bash
# Create output directories for each analysis step
mkdir -p results/qc/raw \
         results/qc/trimmed \
         results/trimmed \
         results/alignment \
         results/variants

tree -L 3 results/  # Inspect the output directory structure
```

```text
results/
├── alignment
├── qc
│   ├── raw
│   └── trimmed
├── trimmed
└── variants
```

The `-p` option creates missing parent directories
and allows the command to be executed again
without errors if the directories already exist.

| Directory | Contents |
| --- | --- |
| `results/qc/raw/` | Quality reports for the original reads |
| `results/qc/trimmed/` | Quality reports for the processed reads |
| `results/trimmed/` | FASTQ files after trimming |
| `results/alignment/` | SAM and BAM alignments |
| `results/variants/` | Genomic variants in VCF format |

<details>
<summary>Project structure after completing the analysis</summary>

```text
results/
├── alignment
│   ├── IRCA-F2-5026.bam
│   ├── IRCA-F2-5026.coverage.tsv
│   ├── IRCA-F2-5026.fixmate.bam
│   ├── IRCA-F2-5026.marked.bam
│   ├── IRCA-F2-5026.marked.bam.bai
│   ├── IRCA-F2-5026.namesort.bam
│   ├── IRCA-F2-5026.sam
│   └── IRCA-F2-5026.sorted.bam
├── qc
│   ├── multiqc
│   │   ├── multiqc_data
│   │   └── multiqc_report.html
│   ├── raw
│   │   ├── IRCA-F2-5026_R1_fastqc.html
│   │   ├── IRCA-F2-5026_R1_fastqc.zip
│   │   ├── IRCA-F2-5026_R2_fastqc.html
│   │   └── IRCA-F2-5026_R2_fastqc.zip
│   └── trimmed
│       ├── IRCA-F2-5026.fastp.html
│       ├── IRCA-F2-5026.fastp.json
│       ├── IRCA-F2-5026_R1.trimmed_fastqc.html
│       ├── IRCA-F2-5026_R1.trimmed_fastqc.zip
│       ├── IRCA-F2-5026_R2.trimmed_fastqc.html
│       └── IRCA-F2-5026_R2.trimmed_fastqc.zip
├── trimmed
│   ├── IRCA-F2-5026_R1.trimmed.fastq.gz
│   └── IRCA-F2-5026_R2.trimmed.fastq.gz
└── variants
    ├── IRCA-F2-5026.stats.txt
    ├── IRCA-F2-5026.vcf.gz
    └── IRCA-F2-5026.vcf.gz.tbi

9 directories, 24 files
```

These files will be progressively generated
during the subsequent laboratory modules.

</details>

---

[← 02 — Data download](../02_data_download/README.md) | [Tutorial index](../README.md) | [04 — Quality control →](../04_quality_control/README.md)
