
# 05 — Read trimming and quality comparison

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

## 1. Read trimming and filtering with fastp

[fastp](https://github.com/OpenGene/fastp) allows us to remove
residual adapters and filter reads according to
base quality and sequence length.

Check the variables defined in module 02:

```bash
echo "$SAMPLE"    # Sample identifier
echo "$THREADS"   # Number of threads
ls -lh "$R1" "$R2"  # Check the input FASTQ files
```

If the variables are empty, redefine them following
[module 02](../02_data_download/README.md) before continuing.

```bash
# Trim adapters and filter paired-end reads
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

| Option | Description |
| --- | --- |
| `--in1`, `--in2` | Original FASTQ files |
| `--out1`, `--out2` | Processed FASTQ files |
| `--detect_adapter_for_pe` | Automatic detection of paired-end adapter sequences |
| `--thread` | Number of threads |
| `--html` | HTML report |
| `--json` | JSON report that can be used by MultiQC |

R1 and R2 reads remain paired.
This command does not merge the reads.

<details>
<summary>Output — fastp report</summary>

```text
Detecting adapter sequence for read1...
No adapter detected for read1

Detecting adapter sequence for read2...
No adapter detected for read2

Read1 before filtering:
total reads: 318552
total bases: 31715527
Q20 bases: 31031952(97.8447%)
Q30 bases: 29367035(92.5951%)
Q40 bases: 10873655(34.285%)

Read2 before filtering:
total reads: 318552
total bases: 31415721
Q20 bases: 30850888(98.2021%)
Q30 bases: 29097747(92.6216%)
Q40 bases: 10712528(34.0993%)

Read1 after filtering:
total reads: 318523
total bases: 31712019
Q20 bases: 31028752(97.8454%)
Q30 bases: 29364478(92.5973%)
Q40 bases: 10873330(34.2877%)

Read2 after filtering:
total reads: 318523
total bases: 31413214
Q20 bases: 30849177(98.2045%)
Q30 bases: 29096399(92.6247%)
Q40 bases: 10712351(34.1014%)

Filtering result:
reads passed filter: 637046
reads failed due to low quality: 58
reads failed due to too many N: 0
reads failed due to too short: 0
reads failed due to adapter dimer: 0
reads with adapter trimmed: 72
bases trimmed due to adapters: 2309

Duplication rate: 0.415631%

Insert size peak (evaluated by paired-end reads): 171

JSON report: results/qc/trimmed/IRCA-F2-5026.fastp.json
HTML report: results/qc/trimmed/IRCA-F2-5026.fastp.html

fastp v1.4.0, time used: 22 seconds

real    0m22.861s
user    0m23.349s
sys     0m0.955s
```

</details>

### Read processing results

| Parameter | Value |
| --- | ---: |
| Initial read pairs | 318,552 |
| Retained read pairs | 318,523 |
| Removed reads | 58 |
| Reads subjected to adapter trimming | 72 |
| Bases removed due to adapters | 2,309 |
| Percentage of retained reads | 99.9909% |

Although fastp did not automatically identify
a consensus adapter sequence, it was still able
to remove residual adapters through paired-end
read overlap analysis.

Only 29 read pairs were removed by quality filtering.


## 2. Compare statistics before and after trimming

Use [SeqKit](https://bioinf.shenwei.me/seqkit/)
to directly compare the original and processed
FASTQ files.

```bash
# Compare original and processed FASTQ files
seqkit stats -a \
    "$R1" "$R2" \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
```

The `*` symbol (wildcard) allows us to select both
processed FASTQ files using a single expression.
The `-a` option provides additional statistics.

<details>
<summary>Full output — SeqKit</summary>

```text
file                                              format  type  num_seqs     sum_len  min_len  avg_len  max_len   Q1   Q2   Q3  sum_gap  N50  N50_num  Q20(%)  Q30(%)  AvgQual  GC(%)    sum_n
data/fastq/IRCA-F2-5026_R1.fastq.gz               FASTQ   DNA    318,552  31,715,527       30     99.6      101  101  101  101        0  101  157,008   97.84    92.6    23.52  40.51  152,402
data/fastq/IRCA-F2-5026_R2.fastq.gz               FASTQ   DNA    318,552  31,415,721       30     98.6      101  101  101  101        0  101  155,524    98.2   92.62    27.39  40.71      127
results/trimmed/IRCA-F2-5026_R1.trimmed.fastq.gz  FASTQ   DNA    318,523  31,712,019       30     99.6      101  101  101  101        0  101  156,991   97.85    92.6    23.52  40.51  152,393
results/trimmed/IRCA-F2-5026_R2.trimmed.fastq.gz  FASTQ   DNA    318,523  31,413,214       30     98.6      101  101  101  101        0  101  155,511    98.2   92.62     27.4  40.71      127
```

</details>

### Main statistics

| Parameter | R1 raw | R1 trimmed | R2 raw | R2 trimmed |
| --- | ---: | ---: | ---: | ---: |
| Number of reads | 318,552 | 318,523 | 318,552 | 318,523 |
| Total number of bases | 31,715,527 | 31,712,019 | 31,415,721 | 31,413,214 |
| Average length (bp) | 99.6 | 99.6 | 98.6 | 98.6 |
| Q20 (%) | 97.84 | 97.85 | 98.20 | 98.20 |
| Q30 (%) | 92.60 | 92.60 | 92.62 | 92.62 |
| GC (%) | 40.51 | 40.51 | 40.71 | 40.71 |
| Number of N bases | 152,402 | 152,393 | 127 | 127 |

The statistics confirm the fastp results:

- Only 29 read pairs were removed.
- Average read length and base quality remain
  essentially unchanged.
- The number of undetermined bases in R1 decreases
  by only 9.

The limited effect of the treatment is consistent
with the hypothesis that these data had already
undergone preprocessing before deposition in ENA.

SeqKit provides an independent validation of the results
by calculating statistics directly from the FASTQ files,
without relying on reports generated by fastp.


## 3. Visualise the fastp report

Inspect the generated files:

```bash
ll results/trimmed/     # Inspect processed FASTQ files
ll results/qc/trimmed/  # Inspect quality reports
```

Using the Python HTTP server started in module 04,
navigate to the `trimmed/` directory, corresponding
to `results/qc/trimmed/` in the project filesystem,
and open `IRCA-F2-5026.fastp.html`.

The report allows direct comparison of read
characteristics before and after processing.

## 4. Quality control after trimming

Repeat the FastQC analysis to assess the processed
reads using the same parameters as in the
initial quality control step.

```bash
# Run FastQC on processed paired-end reads
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/trimmed \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz

ll results/qc/trimmed/  # Inspect the generated reports
```

<details>
<summary>Output — FastQC after trimming (excerpt)</summary>

```text
Started analysis of IRCA-F2-5026_R1.trimmed.fastq.gz
Approx 5% complete for IRCA-F2-5026_R1.trimmed.fastq.gz
...
Approx 95% complete for IRCA-F2-5026_R1.trimmed.fastq.gz

Started analysis of IRCA-F2-5026_R2.trimmed.fastq.gz
Approx 5% complete for IRCA-F2-5026_R2.trimmed.fastq.gz
...
Approx 95% complete for IRCA-F2-5026_R2.trimmed.fastq.gz

real    0m9.614s
user    0m10.935s
sys     0m0.481s
```

</details>

The new FastQC reports are:

```text
IRCA-F2-5026_R1.trimmed_fastqc.html
IRCA-F2-5026_R1.trimmed_fastqc.zip
IRCA-F2-5026_R2.trimmed_fastqc.html
IRCA-F2-5026_R2.trimmed_fastqc.zip
```

## 5. Aggregate quality reports with MultiQC

[MultiQC](https://multiqc.info/) collects results
generated by different bioinformatics tools
and integrates them into a single interactive report.

We use MultiQC to compare FastQC reports
for the original and processed reads,
together with fastp statistics.

```bash
# Aggregate raw and trimmed quality reports
time multiqc \
    results/qc/raw \
    results/qc/trimmed \
    --dirs \
    --dirs-depth 1 \
    --force \
    -o results/qc/multiqc
```

| Option | Description |
| --- | --- |
| `results/qc/raw` | Quality reports for the original reads |
| `results/qc/trimmed` | Quality reports for the processed reads |
| `--dirs` | Adds the directory name to sample names |
| `--dirs-depth 1` | Uses the final directory level |
| `--force` | Overwrites an existing report |
| `-o` | Output directory |

<details>
<summary>Output — MultiQC</summary>

```text
/// MultiQC v1.35

     update_config | Prepending directory to sample names
       file_search | Search path: /workspaces/conservation-genomics-lab/results/qc/raw
       file_search | Search path: /workspaces/conservation-genomics-lab/results/qc/trimmed
             fastp | Found 1 reports
            fastqc | Found 4 reports
     write_results | Data        : results/qc/multiqc/multiqc_data   (overwritten)
     write_results | Report      : results/qc/multiqc/multiqc_report.html   (overwritten)
           multiqc | MultiQC complete

real    0m16.697s
user    0m1.751s
sys     0m0.281s
```

</details>

Check which reports have been included:

```bash
# Inspect the reports included in MultiQC
column -t -s $'\t' \
    results/qc/multiqc/multiqc_data/multiqc_sources.txt
```

MultiQC should have identified five sources:

- FastQC — R1 raw
- FastQC — R2 raw
- FastQC — R1 trimmed
- FastQC — R2 trimmed
- fastp — paired-end processing report

## 6. Interpret the MultiQC report

Use the Python server already running in the second terminal.

In the browser, open the `multiqc/` directory
and select `multiqc_report.html`.

Compare the reads before and after processing:

| Parameter | Information |
| --- | --- |
| Per base sequence quality | Changes in quality along the reads |
| Per base N content | Presence of undetermined bases |
| Sequence length distribution | Effect of trimming on read length |
| Adapter content | Presence of residual adapters |
| General Statistics | Comparison of overall statistics |

Pay particular attention to the anomalies observed
in module 04:

- Low base quality at the beginning of R1 reads.
- High frequency of N bases at the second position of R1.
- Variation in read length.

The fastp command used here does not perform systematic
trimming of the initial bases or sliding-window
quality trimming.
Some anomalies may therefore remain after processing.

Effective preprocessing does not necessarily imply
substantial changes in the data or the disappearance
of all FastQC warnings and failures.

---

[← 04 — Quality control](../04_quality_control/README.md) | [Tutorial index](../README.md) | [06 — Read alignment →](../06_read_alignment/README.md)
