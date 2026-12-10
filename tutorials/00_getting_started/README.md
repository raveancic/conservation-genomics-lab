
# 00 — Getting started with GitHub Codespaces

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

## 1. Create your Codespace

Sign in to [GitHub](https://github.com/) and open the
[Conservation Genomics Lab repository](https://github.com/raveancic/conservation-genomics-lab).

Select **Code → Codespaces → Create codespace on main**.

Use a 2-core machine if prompted.

GitHub Codespaces provides an independent Linux environment
with all the bioinformatics software already installed.
No local installation or repository fork is required.

## 2. Open the terminal

In Visual Studio Code, select **Terminal → New Terminal**.

```bash
pwd     # Display the current working directory
nproc   # Check the number of available CPUs
```

The working directory should be:

`/workspaces/conservation-genomics-lab`

## 3. Check the software environment

```bash
# Locate the software required for the laboratory
for TOOL in fastqc multiqc fastp bwa samtools bcftools seqkit python Rscript; do
    command -v "$TOOL"
done
```

The software is installed through the Conda environment
under `/opt/conda/bin/`.

Use the same Bash terminal throughout the laboratory
to preserve the variables defined during the analysis.

## 4. The dataset

We will analyse publicly available sequencing data
from Iranian wild goats (*Capra aegagrus*).

- **12 individuals**
- **24 paired-end FASTQ files**
- **39 autosomal genomic regions**
- **3.978 Mb of reference sequence**

Source: ENA / NextGen —
[Alberto et al., 2018, Nature Communications](https://doi.org/10.1038/s41467-018-03206-y).

---

[← Tutorial index](../README.md) | [01 — Linux and Bash →](../01_linux_and_bash/README.md)
