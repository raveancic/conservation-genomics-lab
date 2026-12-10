# Lab tutorials

**English** | [Italiano](README.it.md)

[← Project README](../README.md)

## From reads to genomic variants

Follow the modules in order. Copy only the commands in Bash blocks, not expected outputs. Work from the project root and keep the same main terminal; if you reopen it, restore the variables from module 02.

FASTQ → FastQC → fastp → MultiQC → BWA → SAMtools → BCFtools → VCF

## Contents

1. [00 — Getting started: GitHub Codespaces](00_getting_started/README.md)
2. [01 — Linux and the Bash terminal](01_linux_and_bash/README.md)
3. [02 — Download sequencing data and reference](02_data_download/README.md)
4. [03 — Explore FASTQ files](03_fastq_exploration/README.md)
5. [04 — Quality control with FastQC](04_quality_control/README.md)
6. [05 — Read trimming and comparative quality control](05_read_trimming/README.md)
7. [06 — Read alignment with BWA](06_read_alignment/README.md)
8. [07 — BAM processing: sorting, mates and duplicates](07_bam_processing/README.md)
9. [08 — Alignment statistics and coverage](08_alignment_statistics/README.md)
10. [09 — Variant calling with BCFtools](09_variant_calling/README.md)
11. [10 — Explore and summarise the VCF](10_variant_exploration/README.md)

## Dataset and validation status

[Dataset v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0) — 12 individuals; the manual workflow analyses IRCA-F2-5026. The workflow through VCF was run in Codespaces on 10 December 2026. Some exploratory commands are included for support; numerical results are pilot observations, not universal thresholds. Joint calling and PCA are not included because they have not been tested yet.

[Technical dataset preparation documentation](../docs/dataset_preparation.md)
