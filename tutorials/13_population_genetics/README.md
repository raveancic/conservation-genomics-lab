# 13 — Population genetics: PCA

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

We use the SNPs filtered in module 12 to explore the genetic structure of the 12 *Capra aegagrus* individuals through Principal Component Analysis (PCA).

Software: [PLINK 1.9](https://www.cog-genomics.org/plink/1.9/), [BCFtools](https://www.htslib.org/) and [R/ggplot2](https://ggplot2.tidyverse.org/). Run the commands from the project root in the `base` environment.

## 1. Prepare the VCF for PLINK

Our reduced reference comprises 39 autosomal segments of 102 kb, with local coordinates. These are not 39 biological chromosomes. To avoid treating two distinct segments of the same chromosome as adjacent during LD pruning, we assign each segment a separate numeric ID.

We retain the mapping table and create a copy of the VCF with numeric names and unique SNP IDs based on position and alleles. The original filtered VCF remains unchanged.

```bash
mkdir -p results/joint/pca

# Check the PLINK version
plink --version

# Assign a numeric ID to each reference segment
awk 'BEGIN {OFS="\t"} {print $1, NR}' \
    data/reference/goat.lab.fasta.fai \
    > results/joint/pca/chromosome_map.tsv

head results/joint/pca/chromosome_map.tsv
```

The test used PLINK v1.9.0 (27 Sep 2026). For example, the mapping assigns number 7 to `chr5_region1`.

```bash
# Rename segments and assign unique SNP IDs
bcftools annotate \
    --rename-chrs results/joint/pca/chromosome_map.tsv \
    --set-id '%CHROM:%POS:%REF:%FIRST_ALT' \
    -Oz \
    -o results/joint/pca/goats.plink.vcf.gz \
    results/joint/filtering/goats.filtered.vcf.gz
```

## 2. Convert the VCF to PLINK format

The PLINK binary format comprises three files:

| Extension | Contents |
|---|---|
| `.bed` | Binary genotype matrix |
| `.bim` | SNP information, positions and alleles |
| `.fam` | Individual identifiers and metadata |

`--chr-set 39 no-x no-y no-xy no-mt` defines the 39 IDs as autosomal for computational purposes. `--double-id` uses the sample ID as both family ID and individual ID; `--keep-allele-order` preserves allele order during conversion. The binary PLINK BED file is not the text BED interval file used for variant calling.

```bash
# Convert VCF to PLINK binary format
plink \
    --vcf results/joint/pca/goats.plink.vcf.gz \
    --chr-set 39 no-x no-y no-xy no-mt \
    --double-id \
    --keep-allele-order \
    --make-bed \
    --threads 2 \
    --out results/joint/pca/goats
```

Excerpt from the test log:

```text
9565 variants loaded from .bim file.
12 samples (0 males, 0 females, 12 ambiguous) loaded from .fam.
...
Total genotyping rate is 0.951403.
9565 variants and 12 samples pass filters and QC.
Note: No phenotypes present.
```

The genotyping rate is 95.14%, i.e. the fraction of non-missing genotypes across the entire matrix. Messages about sex and phenotypes are expected: we have not provided these data and analyse only autosomal segments.

## 3. Select complete genotypes and perform LD pruning

To reduce the effect of missingness on the PCA, we retain only SNPs genotyped in all 12 individuals (`--geno 0`). We retain MAC ≥ 2 and MAF ≥ 0.05 as additional checks; with 12 fully genotyped diploid individuals, MAC ≥ 2 already implies MAF ≥ 2/24.

Linkage disequilibrium (LD) is the non-random association of alleles at different loci. Strongly correlated SNPs may give some regions excessive weight in the PCA. With `--indep-pairwise 50kb 1 0.2`, PLINK uses 50 kb windows, a step of one SNP and an allelic correlation threshold of r² = 0.2 for pruning.

LD estimates from only 12 individuals are imprecise; this is an exploratory criterion to reduce redundancy, not a guarantee of global independence among all SNPs.

```bash
# LD pruning using completely genotyped SNPs
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --geno 0 \
    --mac 2 \
    --maf 0.05 \
    --indep-pairwise 50kb 1 0.2 \
    --threads 2 \
    --out results/joint/pca/goats.ld.complete

wc -l results/joint/pca/goats.ld.complete.prune.*
```

PLINK writes the retained SNP IDs to `goats.ld.complete.prune.in` and those removed by pruning to `goats.ld.complete.prune.out`. In the test, the retained list contained 473 markers (confirmed by the subsequent PCA log). The `.prune.out` list does not necessarily include sites removed before pruning by `--geno`, MAC and MAF.

## 4. Compute the PCA

PCA represents individuals in a new coordinate space that summarises variation in the allele-frequency-standardised genotype matrix. PC1 describes the direction of greatest variance, PC2 the second orthogonal direction, and so on.

We request all 12 eigenvalues (`--pca 12`) to calculate the fraction of variance explained relative to the full spectrum. With 12 individuals and a centred matrix, we expect at most 11 non-zero components.

```bash
# Compute PCA from the LD-pruned complete-case SNP set
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --extract results/joint/pca/goats.ld.complete.prune.in \
    --geno 0 \
    --mac 2 \
    --maf 0.05 \
    --pca 12 \
    --threads 2 \
    --out results/joint/pca/goats.pca.complete
```

Excerpt from the test log:

```text
--extract: 473 variants remaining.
...
Total genotyping rate is exactly 1.
0 variants removed due to missing genotype data (--geno).
0 variants removed due to minor allele threshold(s)
(--maf/--max-maf/--mac/--max-mac).
473 variants and 12 samples pass filters and QC.
Note: No phenotypes present.
Relationship matrix calculation complete.
Warning: Monomorphic variant(s) present; this implies GRM-destabilizing very
rare variants are also present.  You should almost certainly apply a MAF filter
and rerun this calculation, instead of using results from the current run.
--pca: Results saved to results/joint/pca/goats.pca.complete.eigenval and
results/joint/pca/goats.pca.complete.eigenvec .
```

The monomorphic-variant warning appeared in the test despite MAC/MAF filtering. Rather than ignoring it automatically, check the frequencies of the markers actually used.

```bash
# Verify allele frequencies in the final PCA dataset
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --extract results/joint/pca/goats.ld.complete.prune.in \
    --freq \
    --out results/joint/pca/goats.complete.freq

awk 'NR>1 && $5==0 {n++} END {print "Monomorphic SNPs:", n+0}' \
    results/joint/pca/goats.complete.freq.frq
```

```text
Monomorphic SNPs: 0
```

In the reference dataset the frequencies do not support the warning. The `--freq` log reports 473 variants and a genotyping rate of 1. If your check reports monomorphic SNPs, or a genotyping rate below 1, verify the filtering before interpreting the PCA. We do not attribute the warning to a specific bug without further evidence.

```bash
# Inspect PCA coordinates and eigenvalues
cat results/joint/pca/goats.pca.complete.eigenvec
cat results/joint/pca/goats.pca.complete.eigenval
```

<details>
<summary>Test output</summary>

```text
IRCA-F2-5026 IRCA-F2-5026 -0.28369 -0.283216 0.200336 -0.337718 0.248685 -0.196505 -0.337156 -0.593129 0.0744884 -0.103424 -0.140025 -0.288675
IRCA-F2-5064 IRCA-F2-5064 -0.26016 -0.344793 -0.107534 0.41833 0.07817 -0.557167 0.416366 0.149911 -0.123963 -0.119992 -0.0373242 -0.288675
IRCA-F3-0597 IRCA-F3-0597 -0.26073 -0.275866 0.0500884 -0.00235863 -0.340999 0.233687 -0.497445 0.449218 -0.27832 -0.229162 0.141261 -0.288675
IRCA-F3-0600 IRCA-F3-0600 -0.328221 -0.253829 -0.190448 -0.0279411 -0.112799 0.525192 0.333664 -0.0878731 0.259843 0.481687 -0.0176826 -0.288675
IRCA-I11-0001 IRCA-I11-0001 0.432791 -0.0615231 -0.0705483 0.151857 0.129379 0.043405 -0.153262 -0.105497 -0.596672 0.451491 -0.290573 -0.288675
IRCA-I11-0002 IRCA-I11-0002 0.346599 -0.0818156 0.0446102 -0.181251 -0.0893738 -0.253267 -0.150329 0.403701 0.571422 0.137618 -0.389657 -0.288675
IRCA-I11-0003 IRCA-I11-0003 0.402254 -0.123387 -0.137171 -0.0261732 0.0277133 0.378638 0.292754 -0.151589 0.00834062 -0.666533 -0.151585 -0.288675
IRCA-I6-5237 IRCA-I6-5237 -0.152389 0.338118 0.285438 -0.556938 0.261832 -0.0085303 0.363048 0.325944 -0.281908 0.013785 0.0336372 -0.288675
IRCA-K12-0005 IRCA-K12-0005 0.38848 -0.110324 0.0966024 -0.103855 -0.198025 -0.183349 0.0603074 -0.156074 0.0748777 0.137267 0.779862 -0.288675
IRCA-K7-0009 IRCA-K7-0009 -0.156477 0.534478 -0.499833 -0.102644 -0.478083 -0.221017 -0.0482506 -0.222711 -0.0541812 -0.0543442 -0.104484 -0.288675
IRCA-M12-0008 IRCA-M12-0008 -0.0657353 0.371592 0.658778 0.499708 -0.168905 0.124013 0.0109909 -0.145329 0.130623 -0.0151939 -0.090135 -0.288675
IRCA-M7-0652 IRCA-M7-0652 -0.0627224 0.290566 -0.330319 0.268984 0.642406 0.114901 -0.290687 0.133428 0.215448 -0.033198 0.266706 -0.288675
1.55109
1.1147
0.90478
0.808583
0.78712
0.742722
0.658214
0.613781
0.581121
0.536936
0.494316
-1.55431e-15
```

</details>

The `.eigenvec` file contains FID, IID and each individual's coordinates along the principal components. `.eigenval` contains the eigenvalues. The final value of approximately −1.55 × 10⁻¹⁵ is numerically zero. The sign of an axis can flip without changing the relative PCA structure.

## 5. Geographic sample metadata

Sample IDs, sampling localities and coordinates were retrieved from the original [ENA](https://www.ebi.ac.uk/ena/browser/home) records. The `goats.population.tsv` table adds a teaching classification of localities into four broad geographic regions. These assignments are geographic proposals, not clusters inferred from PCA, and have not yet been individually verified against a published supplementary table.

```bash
# Inspect geographic metadata
column -t -s $'\t' data/metadata/goats/goats.population.tsv
```

<details>
<summary>Test output</summary>

```text
sample         run        accession     latitude           longitude          city                  locality     region
IRCA-F2-5026   ERR340344  SAMEA2065213  39.158 degrees     46.694 degrees     kalibar               Arasbaran    Iranian Azerbaijan
IRCA-F2-5064   ERR340343  SAMEA2065214  39.246 degrees     46.843 degrees     kalibar               Arasbaran    Iranian Azerbaijan
IRCA-F3-0597   ERR340336  SAMEA2065216  38.882 degrees     46.657 degrees     kalibar               arasbaran    Iranian Azerbaijan
IRCA-F3-0600   ERR340342  SAMEA2065217  38.92 degrees      46.87 degrees      kalibar               arasbaran    Iranian Azerbaijan
IRCA-I11-0001  ERR340333  SAMEA2065221  34.598 degrees     48.201 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I11-0002  ERR340329  SAMEA2065222  34.595 degrees     48.208 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I11-0003  ERR340341  SAMEA2065223  34.6 degrees       48.208 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I6-5237   ERR340331  SAMEA2065224  37.16 degrees      48.39 degrees      ardebil               karnagh      Alborz
IRCA-K12-0005  ERR340335  SAMEA2065225  34.209 degrees     49.048 degrees     Malayer               Lashgar Dar  Zagros
IRCA-K7-0009   ERR340338  SAMEA2065226  36.679409 degrees  49.368903 degrees  Manjil                Tarom sofla  Alborz
IRCA-M12-0008  ERR340348  SAMEA2065227  34.178 degrees     50.344 degrees     arak                  khomein      Markazi
IRCA-M7-0652   ERR340328  SAMEA2065421  36.650299 degrees  50.265433 degrees  moalem kalaye Qazvin  Alamout      Alborz
```

</details>

## 6. Visualise the PCA: My goat

The R script [`scripts/plot_goat_pca.R`](../../scripts/plot_goat_pca.R) matches samples to geographic metadata, calculates the variance explained by each component (eigenvalue divided by the sum of eigenvalues) and produces a PC1–PC2 plot.

Set your goat ID (the same one used in module 11). Each point represents one individual; colour indicates the proposed geographic region. Your individual retains its regional colour but is highlighted with a diamond and the label `My goat`.

```bash
# Select your own goat and generate the personalised plot
MY_GOAT=IRCA-F2-5026
Rscript scripts/plot_goat_pca.R "$MY_GOAT"
```

```text
Selected individual: IRCA-F2-5026
PC1: 17.64 %
PC2: 12.68 %
Plot saved to: results/joint/pca/IRCA-F2-5026.pca.png
```

Open the PNG file from the VS Code Explorer. In the test, PC1 and PC2 together explain 30.32% of the variance. The four individuals assigned to Zagros separate along PC1, while PC2 mainly distinguishes Arasbaran individuals from those sampled at the other northern and central localities.

The result suggests genetic structure associated with geography, but does not demonstrate the existence of four distinct populations. We have 12 individuals, selected genomic regions and 473 markers after pruning; the PCA is exploratory. The main pattern in the test remained similar after excluding `chr5_region1` (457 SNPs), the high-depth region observed in module 08.

**Discussion:** where does your individual fall relative to the others? Is genetic structure consistent with sampling localities? What limitations arise from sample size and marker selection? Defining conservation units would require additional data and analyses beyond PCA.

## 7. Save the results

Retain the final files before stopping the Codespace. You can download them from the VS Code Explorer (right-click → Download).

```bash
# Locate the final results
ls -lh \
    results/joint/goats.joint.vcf.gz* \
    results/joint/goats.joint.stats.txt \
    results/joint/filtering/goats.filtered.vcf.gz* \
    results/joint/filtering/goats.filtered.stats.txt \
    results/joint/pca/chromosome_map.tsv \
    results/joint/pca/goats.ld.complete.prune.in \
    results/joint/pca/goats.pca.complete.eigenvec \
    results/joint/pca/goats.pca.complete.eigenval \
    "results/joint/pca/${MY_GOAT}.pca.png"
```

Also retain your personal BAM and BAI in `results/alignment/`. If the Python QC report server is still running, stop it with `Ctrl+C` in its terminal. Stop the Codespace when finished and do not delete it before saving the necessary data.

The laboratory has thus followed the path from FASTQ reads to population genetic structure through alignment, variant calling, filtering and PCA.

---

[← Previous module](../12_variant_filtering/README.md) | [Tutorial index](../README.md)
