# Conservation Genomics Lab

**English** | [Italiano](README.it.md)

A hands-on bioinformatics laboratory for university
students attending the Conservation Genetics course.

## Case study: Iranian wild goats

This laboratory uses publicly available whole-genome
sequencing data from 12 Iranian wild goats
(*Capra aegagrus*).

## Getting started

1. Sign in to GitHub.
2. Open this repository.
3. Click Code > Codespaces.
4. Create a codespace on the main branch.
5. Open the terminal and follow the laboratory tutorial.

All required bioinformatics software is provided
within the Codespaces environment.

## Learning objectives

- Become familiar with Linux and the command line.
- Understand FASTQ, FASTA, SAM, BAM and VCF formats.
- Assess sequencing quality.
- Perform read trimming and alignment.
- Identify PCR duplicates.
- Estimate sequencing depth and coverage.
- Identify genomic variants.
- Explore genetic diversity and population structure.

## Bioinformatics workflow

| Step | Analysis | Software |
|---|---|---|
| 01 | Linux environment and FASTQ inspection | Bash |
| 02 | Quality control | FastQC |
| 03 | Adapter and quality trimming | fastp |
| 04 | Post-trimming quality control | FastQC / MultiQC |
| 05 | Read alignment | BWA |
| 06 | BAM processing | SAMtools |
| 07 | PCR duplicate identification | SAMtools |
| 08 | Sequencing depth and coverage | SAMtools |
| 09 | Variant calling | BCFtools |
| 10 | Variant filtering | BCFtools |
| 11 | Principal component analysis | PLINK / R |

## Dataset

- Species: *Capra aegagrus*
- Geographic origin: Iran
- Individuals: 12
- Sequencing technology: Illumina paired-end
- Data source: ENA / NextGen
- Original reference: CHIR1.0 (GCA_000317765.1)
- Reduced reference: 39 genomic regions, approximately 4 Mb

The teaching dataset contains a subset of real
sequencing reads and their deposited quality scores.

Reads were selected using published alignments and
recovered from the original ENA FASTQ files.
Duplicate reads were retained.

The dataset was reduced to enable computational
analyses in a standard GitHub Codespaces environment.

## Reference publication

Alberto et al. (2018).
Convergent genomic signatures of domestication
in sheep and goats.
Nature Communications 9, 813.

https://doi.org/10.1038/s41467-018-03206-y

## Repository structure

    .devcontainer/   Software environment
    data/            Input data and metadata
    scripts/         Utility scripts
    tutorials/       Laboratory instructions
    docs/            Dataset preparation and documentation
    results/         Student-generated results

## Dataset limitations

The deposited FASTQ files appear to have undergone
preprocessing before deposition.

This reduced dataset is intended for teaching and
does not represent a complete whole-genome analysis.

No synthetic reads, artificial adapters or modified
genotypes were introduced.

## Laboratory tutorials

Follow the step-by-step laboratory instructions:

- [English tutorials](tutorials/README.md)
- [Italian tutorials](tutorials/README.it.md)
