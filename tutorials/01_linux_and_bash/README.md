
# 01 — Linux and the Bash terminal

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

## 1. Identify your working environment

```bash
whoami      # Display the current username
hostname    # Display the hostname of the remote machine
pwd         # Display the current working directory
```

The working directory should be:

```text
/workspaces/conservation-genomics-lab
```

## 2. Explore the filesystem

```bash
ls          # List files and directories
ll          # List files with detailed information
tree -L 2   # Display the directory structure up to two levels
```

`ll` is an alias for `ls -alh`, which also displays hidden files,
permissions and file sizes in a human-readable format.

<details>
<summary>Example output — Project structure</summary>

```text
.
├── README.it.md
├── README.md
├── data
│   ├── fastq
│   ├── metadata
│   └── reference
├── docs
│   ├── dataset_preparation.md
│   └── preparation_scripts
├── results
│   ├── alignment
│   ├── qc
│   ├── trimmed
│   └── variants
├── scripts
└── tutorials
```

This structure represents the project during the analysis.
Some directories will be created in subsequent modules.

</details>

## 3. Navigate between directories

```bash
cd data     # Move into the data directory
ll          # List the directory contents
cd ..       # Move back to the parent directory
pwd         # Check the current working directory
```

An absolute path starts from the root of the filesystem (`/`),
whereas a relative path starts from the current working directory.

The main project directories are:

- `data/` — data and metadata
- `docs/` — technical documentation
- `scripts/` — bioinformatics scripts
- `tutorials/` — laboratory instructions
- `results/` — analysis results

Run the following commands from the project root directory.

## 4. Explore the sample metadata

```bash
cat data/metadata/goats/lab_samples.tsv  # Display the sample metadata

# Format the tab-separated file into aligned columns
column -t -s $'\t' data/metadata/goats/lab_samples.tsv
```

<details>
<summary>Output — Metadata for the 12 individuals</summary>

```text
sample         run_accession  R1                         R2
IRCA-F2-5026   ERR340344      IRCA-F2-5026_R1.fastq.gz   IRCA-F2-5026_R2.fastq.gz
IRCA-F2-5064   ERR340343      IRCA-F2-5064_R1.fastq.gz   IRCA-F2-5064_R2.fastq.gz
IRCA-F3-0597   ERR340336      IRCA-F3-0597_R1.fastq.gz   IRCA-F3-0597_R2.fastq.gz
IRCA-F3-0600   ERR340342      IRCA-F3-0600_R1.fastq.gz   IRCA-F3-0600_R2.fastq.gz
IRCA-I11-0001  ERR340333      IRCA-I11-0001_R1.fastq.gz  IRCA-I11-0001_R2.fastq.gz
IRCA-I11-0002  ERR340329      IRCA-I11-0002_R1.fastq.gz  IRCA-I11-0002_R2.fastq.gz
IRCA-I11-0003  ERR340341      IRCA-I11-0003_R1.fastq.gz  IRCA-I11-0003_R2.fastq.gz
IRCA-I6-5237   ERR340331      IRCA-I6-5237_R1.fastq.gz   IRCA-I6-5237_R2.fastq.gz
IRCA-K12-0005  ERR340335      IRCA-K12-0005_R1.fastq.gz  IRCA-K12-0005_R2.fastq.gz
IRCA-K7-0009   ERR340338      IRCA-K7-0009_R1.fastq.gz   IRCA-K7-0009_R2.fastq.gz
IRCA-M12-0008  ERR340348      IRCA-M12-0008_R1.fastq.gz  IRCA-M12-0008_R2.fastq.gz
IRCA-M7-0652   ERR340328      IRCA-M7-0652_R1.fastq.gz   IRCA-M7-0652_R2.fastq.gz
```

</details>

The TSV (Tab-Separated Values) file contains four columns:

| Column | Description |
| --- | --- |
| `sample` | Biological sample identifier |
| `run_accession` | Sequencing run identifier in ENA |
| `R1` | Forward FASTQ filename |
| `R2` | Reverse FASTQ filename |

We will start our analysis with individual **IRCA-F2-5026**,
corresponding to accession [ERR340344](https://www.ebi.ac.uk/ena/browser/view/ERR340344).

---

[← 00 — GitHub Codespaces](../00_getting_started/README.md) | [Tutorial index](../README.md) | [02 — Data download →](../02_data_download/README.md)
