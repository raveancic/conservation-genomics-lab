# 02 — Download sequencing data and reference

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Download and verify the paired-end reads of one individual and the reduced reference.

**Software:** [curl](https://curl.se/) · [GitHub Releases](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0) · [GNU Bash](https://www.gnu.org/software/bash/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Set analysis variables

**Why?** Variables avoid repeatedly typing paths and make commands reusable. All students use the same individual in this first exercise. Keep this terminal open; rerun this block to restore variables in a new terminal.

```bash
SAMPLE=IRCA-F2-5026
THREADS=2
BASE_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/dataset-v1.0
REF=data/reference/goat.lab.fasta
R1=data/fastq/${SAMPLE}_R1.fastq.gz
R2=data/fastq/${SAMPLE}_R2.fastq.gz

echo "$SAMPLE"
echo "$R1"
echo "$R2"
```

## Action 2 — Download R1 and R2

**Why?** Paired-end sequencing reads opposite ends of a library fragment. R1 and R2 are stored separately but their order and identifiers match. `curl -fL` fails on HTTP errors and follows redirects; `-o` sets the output file.

```bash
mkdir -p data/fastq data/reference
curl -fL "$BASE_URL/${SAMPLE}_R1.fastq.gz" -o "$R1"
curl -fL "$BASE_URL/${SAMPLE}_R2.fastq.gz" -o "$R2"
ll data/fastq/
```

**Expected result:** Two compressed FASTQ files, about 28 MiB each.

## Action 3 — Download and inspect the reference

**Why?** FASTA contains nucleotide sequences; FAI indexes their names, lengths and file offsets for random access. The teaching reference is derived from CHIR1.0 (GCA_000317765.1).

```bash
curl -fL "$BASE_URL/goat.lab.fasta" -o "$REF"
curl -fL "$BASE_URL/goat.lab.fasta.fai" -o "${REF}.fai"
ll data/reference/
head "$REF"
cat "${REF}.fai"
```

**Expected result:** 39 segments of 102,000 bp (100,000 bp core plus 1,000 bp padding at each end).

## Action 4 — Verify integrity

**Why?** SHA256 fingerprints detect differences between the downloaded files and those prepared on the HPC. Select only the entries corresponding to the downloaded sample and reference.

```bash
grep -E "data/fastq/${SAMPLE}_R[12]\.fastq\.gz$|data/reference/" \
    data/metadata/goats/SHA256SUMS \
    | sha256sum -c -
```

**Expected result:** Four lines ending in `OK`. If any file fails, download it again before continuing.

## Notes and interpretation

Coordinates in the reduced reference are local to the named segments, not the original chromosome coordinates. See [dataset preparation](../../docs/dataset_preparation.md) for provenance.

---

[← Previous module](../01_linux_and_bash/README.md) | [Tutorial index](../README.md) | [Next module →](../03_fastq_exploration/README.md)
