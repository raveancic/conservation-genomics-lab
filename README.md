# Conservation Genomics Lab

A hands-on bioinformatics laboratory for university students attending the Conservation Genetics course.

## Case study: Galápagos giant tortoises

This laboratory explores the genetic diversity and population structure of Galápagos giant tortoises using publicly available whole-genome sequencing data.

## Learning objectives

Students will learn how to process next-generation sequencing data, from raw sequencing reads to population genomic analyses.

## Bioinformatics workflow

| Step | Analysis | Software |
|---|---|---|
| 01 | FASTQ inspection | Linux / Bash |
| 02 | Quality control | FastQC |
| 03 | Adapter and quality trimming | fastp |
| 04 | Post-trimming quality control | FastQC / MultiQC |
| 05 | Read alignment | BWA |
| 06 | BAM processing | SAMtools |
| 07 | PCR duplicate identification | SAMtools |
| 08 | Sequencing depth and coverage | SAMtools |
| 09 | Variant calling | BCFtools |
| 10 | Variant filtering | BCFtools / PLINK |
| 11 | Principal component analysis | PLINK / R |

## Computational environment

The laboratory is designed to run in a reproducible Linux environment using GitHub Codespaces.

## Dataset

- BioProject: PRJNA761229
- Organism: Galápagos giant tortoises (*Chelonoidis* spp.)
- Data source: NCBI SRA / European Nucleotide Archive

## Project status

Under development.