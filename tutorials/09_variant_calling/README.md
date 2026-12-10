# 09 — Variant calling with BCFtools

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Infer variants and diploid genotypes from the processed BAM.

**Software:** [BCFtools](https://www.htslib.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Inspect the target intervals

**Why?** The BED file defines the core intervals in local reference coordinates (zero-based start, end excluded). The extra 1,000 bp at each end were included to help mapping near the core boundaries; they are not targeted for variant calling.

```bash
head data/metadata/goats/targets.core.lab.bed
wc -l data/metadata/goats/targets.core.lab.bed
```

**Expected result:** 39 intervals of 100,000 bp each (3.9 Mb in total).

## Action 2 — Run mpileup and call

**Why?** mpileup combines alignment and base-quality evidence to compute genotype likelihoods; call uses these to infer variants and genotypes. The pipe streams uncompressed BCF (`-Ou`) between the tools. The subshell uses pipefail to propagate a failure from either tool without changing the main interactive shell.

```bash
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

**Expected result:** Pilot: one sample, diploid default, runtime about 11.6 seconds. The output is a BGZF-compressed VCF of candidate variants.

## Notes and interpretation

Parameters: `-f` reference FASTA; `-R` target regions; `-q 20` minimum MAPQ; `-Q 20` minimum base quality; `-a FORMAT/DP,FORMAT/AD` per-sample depth and allele depths; `-m` multiallelic caller; `-v` variant sites only; `-Oz` compressed VCF. Default mpileup filters exclude marked duplicates and cap depth at 250 reads per input file at a position. No final variant or genotype quality filtering has been applied.

A variant-only VCF does not report all confidently homozygous-reference sites. Do not combine separate variant-only VCFs to infer population genotypes by treating absent records as 0/0. A multisample joint call would be needed.

---

[← Previous module](../08_alignment_statistics/README.md) | [Tutorial index](../README.md) | [Next module →](../10_variant_exploration/README.md)
