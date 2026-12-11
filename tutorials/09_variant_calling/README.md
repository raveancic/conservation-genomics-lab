---
noteId: "61f74f30f55c11f19ebb4399050ad0a8"
tags: []

---

# 09 — Variant calling with BCFtools

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

After BAM processing and coverage assessment, we use
[BCFtools](https://www.htslib.org/) to identify differences between
the individual's genome and the reference and infer diploid
genotypes from the sequencing evidence.

## 1. Exploring target intervals

The laboratory reference contains 39 segments of 102,000 bp:
100,000 bp of target sequence (core) and an additional 1,000 bp
(padding) at each end. Padding reduces alignment boundary effects;
variant calling is restricted to the core intervals.

```bash
# Inspect the target intervals
head data/metadata/goats/targets.core.lab.bed

# Count target intervals
wc -l data/metadata/goats/targets.core.lab.bed
```

<details>
<summary>Output — First ten intervals and total interval count</summary>

```text
chr1_region2    1000    101000
chr2_region1    1000    101000
chr3_region1    1000    101000
chr3_region2    1000    101000
chr4_region1    1000    101000
chr4_region2    1000    101000
chr5_region1    1000    101000
chr5_region2    1000    101000
chr6_region1    1000    101000
chr6_region2    1000    101000
39 data/metadata/goats/targets.core.lab.bed
```

</details>

The BED file contains three columns:

| Field | Description |
| --- | --- |
| 1 — Chromosome | Reference segment name |
| 2 — Start | 0-based, inclusive start coordinate |
| 3 — End | Exclusive end coordinate |

The BED interval `1000–101000` corresponds to positions
`1001–101000` in the 1-based inclusive coordinates used in the VCF.

```text
Reference:  1       1001                    101000      102000
            |--------|-------------------------|----------|
             padding          core               padding
              1 kb           100 kb                1 kb
```

The total length of the targets is:

```text
39 × (101000 - 1000) = 3,900,000 bp
```

Coordinates are local to the reduced reference, not the original
chromosome coordinates of the goat genome. Restricting regions
does not guarantee that the full span of an indel stays within
the core interval.

## 2. From BAM to genotype

### BCFtools mpileup

At each position, `mpileup` collects evidence from aligned reads,
accounting for the CIGAR, base qualities and alignment qualities.
It estimates genotype likelihoods (P(data | genotype)).

### BCFtools call

`call` uses genotype likelihoods and a statistical model to infer
the alleles present and the genotype of the sample.

Consider a schematic example of a biallelic SNP, not an actual
result from our dataset, assuming high-quality observations:

```text
Reference: A
Reads:     A A A A A A G G G G G G

REF = A
ALT = G
DP  = 12
AD  = 6,6
```

| Genotype | Interpretation | Expected evidence |
| --- | --- | --- |
| `0/0` (A/A) | Homozygous reference | Mostly A |
| `0/1` (A/G) | Heterozygous | Both A and G |
| `1/1` (G/G) | Homozygous alternate | Mostly G |

In this example, a heterozygous genotype is plausible. The caller
does not simply apply a 50% threshold: it also considers the
quality of the observations, error probabilities and the statistical
model. A likelihood is not the posterior probability that a
genotype is correct.

Likelihoods can be represented in the `PL` field (Phred-scaled
likelihoods), where the lowest value corresponds to the genotype
with the highest likelihood. The `GT` field represents the
inferred genotype. The `/` symbol indicates unphased alleles.

## 3. Variant calling

We use the final indexed BAM from module 07, the same reference
used for alignment, and the BED file containing the core intervals.

```bash
# Compute genotype likelihoods and call variants
time (
    set -o pipefail

    bcftools mpileup \
        -Ou \
        -f "$REF" \
        -R data/metadata/goats/targets.core.lab.bed \
        -q 20 \
        -Q 20 \
        -a FORMAT/DP,FORMAT/AD \
        results/alignment/${SAMPLE}.marked.bam \
    | bcftools call \
        -mv \
        -Oz \
        -o results/variants/${SAMPLE}.vcf.gz
)
```

### mpileup parameters

| Parameter | Description |
| --- | --- |
| `-Ou` | Uncompressed binary BCF streamed through the pipe |
| `-f "$REF"` | Indexed reference FASTA |
| `-R` | BED file containing target regions |
| `-q 20` | Minimum read mapping quality |
| `-Q 20` | Minimum base quality |
| `-a FORMAT/DP,FORMAT/AD` | Adds sample-level and allele-specific depth |

### call parameters

| Parameter | Description |
| --- | --- |
| `-m` | Multiallelic variant calling model |
| `-v` | Reports variant calls only |
| `-Oz` | BGZF-compressed VCF |
| `-o` | Output file |

The pipe (`|`) transfers BCF from `mpileup` to `call` without
writing an intermediate file. `set -o pipefail` allows a failure
in either program to be detected; the parentheses restrict this
setting to a subshell.

<details>
<summary>Output — Variant calling for IRCA-F2-5026</summary>

```text
Note: none of --samples-file, --ploidy or --ploidy-file given, assuming all sites are diploid
[mpileup] 1 samples in 1 input files
[mpileup] maximum number of reads per input file set to -d 250

real    0m12.243s
user    0m12.962s
sys     0m0.308s
```

</details>

| Message | Interpretation |
| --- | --- |
| `assuming all sites are diploid` | No ploidy was specified; two alleles per site are assumed, appropriate for these autosomal intervals |
| `1 samples in 1 input files` | One sample identified in one BAM |
| `-d 250` | Default depth limit per position and input file |
| `real 0m12.243s` | Elapsed time in the test run |

The limit of 250 applies to individual positions, not the mean
depth of a segment. We have not changed it in this exercise.

### Filters and depth

By default, `mpileup` excludes unmapped, secondary, QC-failed and
duplicate-marked records. It also applies its own rules for read
pairs, overlapping mates and base quality adjustment near uncertain
alignments (BAQ). Therefore, VCF depth may differ from the depth
calculated in module 08, even with the same Q20 thresholds.

`FORMAT/DP` describes the depth of sufficiently high-quality
observations for the sample, while `FORMAT/AD` reports allele
support in REF, ALT1, ALT2, etc. order. The sum of AD values
is not necessarily identical to DP.

## 4. Generated VCF file

```bash
# Check the generated VCF file
ll results/variants/${SAMPLE}.vcf.gz
```

The generated file is `IRCA-F2-5026.vcf.gz`, containing candidate
variants, including nucleotide substitutions and small indels.
No final variant or genotype quality filtering has been applied,
for example on QUAL, DP or genotype quality.

With `-v`, a site absent from the VCF does not necessarily have
a `0/0` genotype: it may match the reference, have insufficient
coverage or not have been called as a variant.

For population analyses, do not treat absent records in individual
variant-only VCFs as homozygous reference genotypes. Joint variant
calling across multiple sample BAMs is an appropriate strategy,
keeping missing genotypes distinct from `0/0` genotypes.

In module 10, we will index and explore the VCF and its statistics.

For further information: [BCFtools manual](https://samtools.github.io/bcftools/bcftools.html).

---

[← 08 — Alignment statistics and coverage](../08_alignment_statistics/README.md) | [Tutorial index](../README.md) | [10 — Variant exploration →](../10_variant_exploration/README.md)
