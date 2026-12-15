# 12 — Variant and genotype filtering

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

Before computing the PCA, we select a set of SNPs and genotypes with sufficient support. We use [BCFtools](https://www.htslib.org/) and the multisample VCF produced in module 11. Run commands from the project root in the `base` environment.

These filters were chosen for this exploratory exercise; they are not universal thresholds. No individuals are removed.

## 1. Select biallelic SNPs

We retain SNPs with exactly two alleles (`-m2 -M2`), excluding indels and other variant types (`-v snps`). We also require site quality `QUAL` ≥ 30. QUAL measures support for the presence of a variant, not the reliability of each genotype.

```bash
mkdir -p results/joint/filtering

# Select biallelic SNPs with QUAL >= 30
bcftools view \
    -m2 -M2 -v snps \
    -i 'QUAL>=30' \
    -Oz \
    -o results/joint/filtering/goats.snps.vcf.gz \
    results/joint/goats.joint.vcf.gz

bcftools index -t results/joint/filtering/goats.snps.vcf.gz
bcftools index -n results/joint/filtering/goats.snps.vcf.gz
```

```text
32375
```

## 2. Filter individual genotypes

Depth `FORMAT/DP` refers to an individual at a given position. We use the `+setGT` plugin to set genotypes with DP below 5 or unavailable to missing (`./.`). The `|` operator in the condition works at the individual sample level; the entire site is not removed.

Illustrative example: a `1/1` genotype with DP=3 becomes `./.`, whereas a `0/1` genotype with DP=12 is retained.

```bash
# Mask low-depth genotypes
bcftools +setGT \
    results/joint/filtering/goats.snps.vcf.gz \
    -Oz \
    -o results/joint/filtering/goats.masked.vcf.gz \
    -- -t q -n . -i 'FMT/DP<5 | FMT/DP="."' 
```

```text
Filled 141320 alleles
```

The plugin message reports the number of alleles processed, not the number of SNPs removed or necessarily the number of genotypes that became missing for the first time.

## 3. Recalculate allele annotations

After modifying genotypes, the original allele counts no longer necessarily describe the dataset. The `+fill-tags` plugin updates annotations from the current genotypes.

| Field | Meaning |
|---|---|
| AC | Number of copies of the ALT allele in called genotypes |
| AN | Total number of called alleles |
| MAF | Minor allele frequency |
| F_MISSING | Fraction of missing genotypes |

```bash
# Recalculate allele counts and missingness
bcftools +fill-tags \
    results/joint/filtering/goats.masked.vcf.gz \
    -Oz \
    -o results/joint/filtering/goats.annotated.vcf.gz \
    -- -t AC,AN,MAF,F_MISSING
```

## 4. Filter by missingness and minor allele count

With 12 diploid individuals we can observe up to 24 allele copies per site. We require:

- `F_MISSING<=0.10`: at most one individual with a missing genotype (1/12 = 8.33%).
- `AC>=2`: at least two copies of the ALT allele.
- `(AN-AC)>=2`: at least two copies of the REF allele.

The last two conditions are equivalent to MAC ≥ 2 for biallelic SNPs. They remove monomorphic sites and singletons (alleles observed only once).

```bash
# Filter sites by missingness and minor allele count
bcftools view \
    -i 'F_MISSING<=0.10 && AC>=2 && (AN-AC)>=2' \
    -Oz \
    -o results/joint/filtering/goats.filtered.vcf.gz \
    results/joint/filtering/goats.annotated.vcf.gz

bcftools index -t results/joint/filtering/goats.filtered.vcf.gz
```

## 5. Inspect the filtered dataset

Compare record counts at the different filtering stages.

```bash
# Count variants at each filtering step
for VCF in \
    results/joint/goats.joint.vcf.gz \
    results/joint/filtering/goats.snps.vcf.gz \
    results/joint/filtering/goats.filtered.vcf.gz
do
    echo "$(basename "$VCF"): $(bcftools index -n "$VCF")"
done
```

```text
goats.joint.vcf.gz: 40419
goats.snps.vcf.gz: 32375
goats.filtered.vcf.gz: 9565
```

```bash
# Generate variant and per-sample statistics
bcftools stats -s - \
    results/joint/filtering/goats.filtered.vcf.gz \
    > results/joint/filtering/goats.filtered.stats.txt

grep '^SN' results/joint/filtering/goats.filtered.stats.txt
```

```text
SN      0       number of samples:      12
SN      0       number of records:      9565
SN      0       number of no-ALTs:      0
SN      0       number of SNPs: 9565
SN      0       number of MNPs: 0
SN      0       number of indels:       0
SN      0       number of others:       0
SN      0       number of multiallelic sites:   0
SN      0       number of multiallelic SNP sites:       0
```

```bash
# Inspect per-sample counts
grep '^# PSC' results/joint/filtering/goats.filtered.stats.txt
grep '^PSC' results/joint/filtering/goats.filtered.stats.txt
```

<details>
<summary>Test output</summary>

```text
# PSC, Per-sample counts. Note that the ref/het/hom counts include only SNPs, for indels see PSI. The rest include both SNPs and indels.
# PSC   [2]id   [3]sample       [4]nRefHom      [5]nNonRefHom   [6]nHets        [7]nTransitions [8]nTransversions       [9]nIndels      [10]average depth       [11]nSingletons [12]nHapRef     [13]nHapAlt     [14]nMissing
PSC     0       IRCA-F2-5026    5215    1276    3044    3048    1272    0       15.7    25      0       0       30
PSC     0       IRCA-F2-5064    4841    1269    3136    3103    1302    0       11.0    27      0       0       319
PSC     0       IRCA-F3-0597    4811    1012    3241    2993    1260    0       9.9     8       0       0       501
PSC     0       IRCA-F3-0600    4804    1160    3008    2943    1225    0       9.8     3       0       0       593
PSC     0       IRCA-I11-0001   4789    1198    2992    2985    1205    0       9.7     17      0       0       586
PSC     0       IRCA-I11-0002   4578    1163    2689    2713    1139    0       8.9     20      0       0       1135
PSC     0       IRCA-I11-0003   4264    1034    2869    2776    1127    0       8.1     3       0       0       1398
PSC     0       IRCA-I6-5237    5525    1186    2831    2841    1176    0       16.8    104     0       0       23
PSC     0       IRCA-K12-0005   4950    1114    3017    2924    1207    0       9.9     1       0       0       484
PSC     0       IRCA-K7-0009    5015    961     3567    3202    1326    0       15.9    35      0       0       22
PSC     0       IRCA-M12-0008   5464    1081    2989    2874    1196    0       14.9    57      0       0       31
PSC     0       IRCA-M7-0652    5024    842     3243    2912    1173    0       10.0    7       0       0       456
```

</details>

For `IRCA-F2-5026`, we observe 5,215 homozygous reference, 1,276 homozygous alternate, 3,044 heterozygous and 30 missing genotypes. The total is 9,565 SNPs. Individual missingness is 30/9,565 ≈ 0.31%.

`IRCA-I11-0002` and `IRCA-I11-0003` have 11.87% and 14.62% missing genotypes, respectively. The filter in section 4 applies to sites, not individuals: individual missingness can therefore exceed 10%. We retain all individuals and, in the next module, select only SNPs with complete genotypes.

The proportion of heterozygous genotypes among selected SNPs is not equivalent to genome-wide heterozygosity: it excludes invariant sites and depends on the filters applied.

---

[← Previous module](../11_joint_variant_calling/README.md) | [Tutorial index](../README.md) | [Next module →](../13_population_genetics/README.md)
