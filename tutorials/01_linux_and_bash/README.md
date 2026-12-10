# 01 — Linux and the Bash terminal

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Navigate the filesystem and inspect the sample metadata.

**Software:** [GNU Bash](https://www.gnu.org/software/bash/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Identify your environment

**Why?** Find the current user, remote machine and working directory.

```bash
whoami
hostname
pwd
```

**Expected result:** `mambauser`, a Codespaces hostname and the project path.

## Action 2 — List files and navigate

**Why?** `ls` lists files; `ll` is an alias for `ls -alh`; `tree -L 2` shows two levels of the directory hierarchy. `cd` changes directory and `..` refers to its parent.

```bash
ls
ll
tree -L 2
cd data
ll
cd ..
pwd
```

**Expected result:** Return to the project root before continuing. `data/` contains input and metadata; `results/` will contain analysis outputs.

## Action 3 — Inspect sample metadata

**Why?** Read the TSV table, then align its tab-separated columns. Each row associates one individual with an ENA run accession and two FASTQ filenames.

```bash
cat data/metadata/goats/lab_samples.tsv
column -t -s $'\t' data/metadata/goats/lab_samples.tsv
```

**Expected result:** 12 individuals; the example individual is `IRCA-F2-5026` (`ERR340344`).

## Notes and interpretation

Question: What is the difference between an absolute path and a relative path? Which directory contains the sample identifiers?

---

[← Previous module](../00_getting_started/README.md) | [Tutorial index](../README.md) | [Next module →](../02_data_download/README.md)
