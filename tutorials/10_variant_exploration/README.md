# 10 — VCF exploration and statistics

**English** | [Italiano](README.it.md)

[← Tutorial index](../README.md)

In the previous module, we generated a compressed VCF containing candidate variants for sample `IRCA-F2-5026`. We use [BCFtools](https://samtools.github.io/bcftools/bcftools.html) to explore its structure, interpret genotypes and summarise variants.

## 1. VCF indexing and sample verification

As with BAM files, an index allows direct access to genomic intervals without decompressing and reading the entire file. The VCF generated in module 09 is BGZF-compressed; `-t` creates a Tabix index (`.tbi`).

```bash
# Create a Tabix index
bcftools index -t results/variants/${SAMPLE}.vcf.gz

# Count variant records using the index
bcftools index -n results/variants/${SAMPLE}.vcf.gz

# List sample names
bcftools query -l results/variants/${SAMPLE}.vcf.gz
```

```text
14269
IRCA-F2-5026
```

| Command | Description |
| --- | --- |
| `index -t` | Create the Tabix index |
| `index -n` | Count records using the index |
| `query -l` | List sample names |

The VCF contains 14,269 records and a single sample, identified by the `SM` field of the BAM read group. The number of records is not necessarily the number of alternative alleles.

If the VCF is regenerated, its index must also be regenerated (using `index -f -t` to overwrite an existing index).

## 2. VCF structure

The Variant Call Format (VCF) is a tab-delimited text format. Lines beginning with `##` describe metadata, whereas `#CHROM` identifies the columns. Subsequent lines contain variant records.

```bash
# Inspect the VCF header
bcftools view -h results/variants/${SAMPLE}.vcf.gz

# Inspect the first ten variant records
bcftools view -H results/variants/${SAMPLE}.vcf.gz | head
```

<details>
<summary>Full output — VCF header</summary>

```text
##fileformat=VCFv4.2
##FILTER=<ID=PASS,Description="All filters passed">
##bcftoolsVersion=1.25+htslib-1.25
##bcftoolsCommand=mpileup -Ou -f data/reference/goat.lab.fasta -R data/metadata/goats/targets.core.lab.bed -q 20 -Q 20 -a FORMAT/DP,FORMAT/AD results/alignment/IRCA-F2-5026.marked.bam
##reference=file://data/reference/goat.lab.fasta
##contig=<ID=chr1_region2,length=102000>
##contig=<ID=chr2_region1,length=102000>
##contig=<ID=chr3_region1,length=102000>
##contig=<ID=chr3_region2,length=102000>
##contig=<ID=chr4_region1,length=102000>
##contig=<ID=chr4_region2,length=102000>
##contig=<ID=chr5_region1,length=102000>
##contig=<ID=chr5_region2,length=102000>
##contig=<ID=chr6_region1,length=102000>
##contig=<ID=chr6_region2,length=102000>
##contig=<ID=chr7_region2,length=102000>
##contig=<ID=chr8_region1,length=102000>
##contig=<ID=chr8_region2,length=102000>
##contig=<ID=chr9_region2,length=102000>
##contig=<ID=chr10_region1,length=102000>
##contig=<ID=chr10_region2,length=102000>
##contig=<ID=chr11_region1,length=102000>
##contig=<ID=chr11_region2,length=102000>
##contig=<ID=chr12_region1,length=102000>
##contig=<ID=chr13_region1,length=102000>
##contig=<ID=chr13_region2,length=102000>
##contig=<ID=chr14_region1,length=102000>
##contig=<ID=chr14_region2,length=102000>
##contig=<ID=chr16_region1,length=102000>
##contig=<ID=chr16_region2,length=102000>
##contig=<ID=chr17_region1,length=102000>
##contig=<ID=chr19_region1,length=102000>
##contig=<ID=chr19_region2,length=102000>
##contig=<ID=chr20_region1,length=102000>
##contig=<ID=chr22_region1,length=102000>
##contig=<ID=chr22_region2,length=102000>
##contig=<ID=chr24_region2,length=102000>
##contig=<ID=chr25_region1,length=102000>
##contig=<ID=chr25_region2,length=102000>
##contig=<ID=chr26_region1,length=102000>
##contig=<ID=chr26_region2,length=102000>
##contig=<ID=chr27_region1,length=102000>
##contig=<ID=chr28_region1,length=102000>
##contig=<ID=chr28_region2,length=102000>
##ALT=<ID=*,Description="Represents allele(s) other than observed.">
##INFO=<ID=INDEL,Number=0,Type=Flag,Description="Indicates that the variant is an INDEL.">
##INFO=<ID=IDV,Number=1,Type=Integer,Description="Maximum number of raw reads supporting an indel">
##INFO=<ID=IMF,Number=1,Type=Float,Description="Maximum fraction of raw reads supporting an indel">
##INFO=<ID=DP,Number=1,Type=Integer,Description="Raw read depth">
##INFO=<ID=VDB,Number=1,Type=Float,Description="Variant Distance Bias for filtering splice-site artefacts in RNA-seq data (bigger is better)",Version="3">
##INFO=<ID=RPBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Read Position Bias (closer to 0 is better)">
##INFO=<ID=MQBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Mapping Quality Bias (closer to 0 is better)">
##INFO=<ID=BQBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Base Quality Bias (closer to 0 is better)">
##INFO=<ID=MQSBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Mapping Quality vs Strand Bias (closer to 0 is better)">
##INFO=<ID=SCBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Soft-Clip Length Bias (closer to 0 is better)">
##INFO=<ID=SGB,Number=1,Type=Float,Description="Segregation based metric, http://samtools.github.io/bcftools/rd-SegBias.pdf">
##INFO=<ID=MQ0F,Number=1,Type=Float,Description="Fraction of MQ0 reads (smaller is better)">
##FORMAT=<ID=PL,Number=G,Type=Integer,Description="List of Phred-scaled genotype likelihoods">
##FORMAT=<ID=DP,Number=1,Type=Integer,Description="Number of high-quality bases">
##FORMAT=<ID=AD,Number=R,Type=Integer,Description="Allelic depths (high-quality bases)">
##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">
##INFO=<ID=AC,Number=A,Type=Integer,Description="Allele count in genotypes for each ALT allele, in the same order as listed">
##INFO=<ID=AN,Number=1,Type=Integer,Description="Total number of alleles in called genotypes">
##INFO=<ID=DP4,Number=4,Type=Integer,Description="Number of high-quality ref-forward , ref-reverse, alt-forward and alt-reverse bases">
##INFO=<ID=MQ,Number=1,Type=Float,Description="Average mapping quality">
##bcftools_callVersion=1.25+htslib-1.25
##bcftools_callCommand=call -mv -Oz -o results/variants/IRCA-F2-5026.vcf.gz; Date=Fri Dec 11 11:48:53 2026
##bcftools_viewVersion=1.25+htslib-1.25
##bcftools_viewCommand=view -h results/variants/IRCA-F2-5026.vcf.gz; Date=Fri Dec 11 12:32:29 2026
#CHROM	POS	ID	REF	ALT	QUAL	FILTER	INFO	FORMAT	IRCA-F2-5026
```

</details>

<details>
<summary>Output — First ten VCF records</summary>

```text
chr1_region2	2684	.	G	T	90.1412	.	DP=13;VDB=0.74324;SGB=-0.590765;RPBZ=-1.61024;MQBZ=0;MQSBZ=0;BQBZ=-0.294392;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=1,7,2,3;MQ=60	GT:PL:DP:AD	0/1:123,0,167:13:8,5
chr1_region2	2779	.	C	T	126.352	.	DP=15;VDB=0.96193;SGB=-0.636426;RPBZ=0.752901;MQBZ=0;MQSBZ=0;BQBZ=-1.71681;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,3,2,5;MQ=60	GT:PL:DP:AD	0/1:159,0,202:15:8,7
chr1_region2	2933	.	CCTGGAAGGCTG	CCTG	138.806	.	INDEL;IDV=4;IMF=0.266667;DP=15;VDB=0.628447;SGB=-0.556411;RPBZ=-1.50276;MQBZ=0.603023;MQSBZ=0;BQBZ=-1.71681;SCBZ=-0.603023;MQ0F=0;AC=1;AN=2;DP4=8,2,3,1;MQ=59.3571	GT:PL:DP:AD	0/1:172,0,255:14:10,4
chr1_region2	3512	.	T	C	121.295	.	DP=14;VDB=0.275478;SGB=-0.616816;RPBZ=1.67829;MQBZ=0;MQSBZ=0;BQBZ=-0.197147;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,3,3,3;MQ=60	GT:PL:DP:AD	0/1:154,0,202:14:8,6
chr1_region2	3608	.	G	A	94.4045	.	DP=10;VDB=0.819532;SGB=-0.590765;RPBZ=-0.31334;MQBZ=0;MQSBZ=0;BQBZ=0.632456;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,3,2,3;MQ=60	GT:PL:DP:AD	0/1:127,0,124:10:5,5
chr1_region2	3654	.	T	C	155.306	.	DP=11;VDB=0.770293;SGB=-0.651104;RPBZ=-1.32983;MQBZ=0;MQSBZ=0;BQBZ=-0.20553;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=1,2,3,5;MQ=60	GT:PL:DP:AD	0/1:189,0,64:11:3,8
chr1_region2	3745	.	A	G	157.323	.	DP=14;VDB=0.526163;SGB=-0.651104;RPBZ=0.194076;MQBZ=0;MQSBZ=0;BQBZ=-0.523345;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,4,5,3;MQ=60	GT:PL:DP:AD	0/1:190,0,147:14:6,8
chr1_region2	4407	.	G	A	104.182	.	DP=16;VDB=0.622148;SGB=-0.616816;RPBZ=-0.976187;MQBZ=0;MQSBZ=0;BQBZ=1.32216;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,5,1,5;MQ=60	GT:PL:DP:AD	0/1:137,0,221:16:10,6
chr1_region2	4542	.	C	A	180.164	.	DP=17;VDB=0.894468;SGB=-0.670168;RPBZ=-0.380188;MQBZ=0;MQSBZ=0;BQBZ=-0.276289;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=3,3,4,6;MQ=60	GT:PL:DP:AD	0/1:213,0,140:16:6,10
chr1_region2	4804	.	G	A	102.305	.	DP=7;VDB=0.444886;SGB=-0.590765;RPBZ=-0.774597;MQBZ=0;MQSBZ=0;BQBZ=0.390803;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,0,3,2;MQ=60	GT:PL:DP:AD	0/1:136,0,40:7:2,5
```

</details>

The header reports the format version (VCFv4.2), the BCFtools version (1.25), the reference, the 39 segments of 102,000 bp, commands and annotation definitions. The last two `bcftools_view...` lines are added when displaying the header.

| Field | Description |
| --- | --- |
| `CHROM` | Reference sequence |
| `POS` | Local 1-based position |
| `ID` | Variant identifier, if available |
| `REF` | Reference allele |
| `ALT` | One or more alternative alleles |
| `QUAL` | Phred-scaled site-level call quality |
| `FILTER` | Record filtering status |
| `INFO` | Site-level annotations |
| `FORMAT` | Order and meaning of per-sample fields |
| `IRCA-F2-5026` | FORMAT values for our individual |

A dot (`.`) in `ID` denotes an unassigned identifier; in `FILTER`, it indicates that record filtering has not been applied. It is not equivalent to `PASS`. The definition of `PASS` in the header does not mean that the variants have passed a filter.

## 3. Genotype extraction and interpretation

With `bcftools query`, we can select only the fields of interest. Square brackets specify fields to extract for each sample; `\t` separates columns and `\n` terminates the record.

```bash
# Extract alleles, genotypes and allelic depths
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT\t%DP\t%AD]\n' \
    results/variants/${SAMPLE}.vcf.gz | head
```

<details>
<summary>Output — Genotypes and allelic depths of the first ten records</summary>

```text
chr1_region2	2684	G	T	0/1	13	8,5
chr1_region2	2779	C	T	0/1	15	8,7
chr1_region2	2933	CCTGGAAGGCTG	CCTG	0/1	14	10,4
chr1_region2	3512	T	C	0/1	14	8,6
chr1_region2	3608	G	A	0/1	10	5,5
chr1_region2	3654	T	C	0/1	11	3,8
chr1_region2	3745	A	G	0/1	14	6,8
chr1_region2	4407	G	A	0/1	16	10,6
chr1_region2	4542	C	A	0/1	16	6,10
chr1_region2	4804	G	A	0/1	7	2,5
```

</details>

| Field | Description |
| --- | --- |
| `GT` | Inferred genotype |
| `PL` | Normalised Phred-scaled genotype likelihoods |
| `DP` | Per-sample depth: high-quality bases according to BCFtools |
| `AD` | Depth for REF and each ALT, in allele order |

### Genotype encoding (GT)

`0` denotes the REF allele; `1` the first ALT; `2` the second ALT, and so on.

| GT | Interpretation |
| --- | --- |
| `0/0` | Homozygous reference |
| `0/1` | Heterozygous REF/ALT1 |
| `1/1` | Homozygous ALT1 |
| `1/2` | Heterozygous for two alternative alleles |
| `./.` | Missing diploid genotype |

The `/` separator indicates an unphased genotype; `|` indicates a phased genotype. This encoding does not automatically identify the maternal or paternal origin of an allele. REF does not necessarily mean ancestral and ALT does not necessarily mean derived.

### Example 1 — Heterozygous SNP

The first record of our VCF contains:

```text
CHROM: chr1_region2
POS:   2684
REF:   G
ALT:   T
QUAL:  90.1412
FORMAT: GT:PL:DP:AD
SAMPLE: 0/1:123,0,167:13:8,5
```

| Field | Value | Interpretation |
| --- | --- | --- |
| GT | `0/1` | G/T genotype |
| PL | `123,0,167` | G/G, G/T, T/T respectively |
| DP | 13 | Per-sample depth |
| AD | `8,5` | 8 observations supporting G, 5 supporting T |

At a diploid biallelic site, PL values are reported in the order `0/0`, `0/1`, `1/1`. The minimum value (0) identifies the genotype with the maximum likelihood; it does not mean that its error probability is zero.

The G/T genotype is the best supported by the data in this example. PL values are derived from genotype likelihoods and are not posterior probabilities; QUAL instead describes confidence in the presence of the variant, not the quality of an individual genotype.

The fraction of observations supporting the alternative allele is:

```text
5 / (8 + 5) = 0.3846 (38.46%)
```

A heterozygote need not have exactly 50% of observations supporting each allele. Random sampling of molecules, depth and mapping bias can affect allele balance. The caller also uses the quality of the evidence, not just the AD ratio.

### Example 2 — Heterozygous deletion

The third VCF record reports:

```text
CHROM: chr1_region2
POS:   2933
REF:   CCTGGAAGGCTG
ALT:   CCTG
FORMAT: GT:PL:DP:AD
SAMPLE: 0/1:172,0,255:14:10,4
```

The REF and ALT sequences contain 12 and 4 bases, respectively. The alternative allele represents an 8 bp deletion relative to the reference:

```text
REF  CCTG GAAGGCTG
ALT  CCTG --------
```

This is a schematic representation of the alleles in the record, not a new read alignment. The `0/1` genotype indicates that the individual carries both alleles; AD reports 10 observations supporting REF and 4 supporting ALT.

In this record, `INFO/DP=15`, whereas `FORMAT/DP=14`. The former reports raw site depth according to BCFtools, while the latter reports high-quality sample depth. These values and the sum of AD need not always agree. Mean depth from module 08 is also a different measure.

### Site-level annotations (INFO)

| Field | Interpretation |
| --- | --- |
| `AC` | Number of copies of each ALT in called genotypes |
| `AN` | Total number of called alleles |
| `DP4` | REF-forward, REF-reverse, ALT-forward and ALT-reverse evidence |
| `MQ` | Mean mapping quality reported by the caller |
| `INDEL` | Flag identifying an indel variant |
| `RPBZ`, `MQBZ`, `BQBZ` | Read position, mapping quality and base quality bias statistics |

For the SNP at 2684, `AC=1;AN=2` indicates one copy of T among two called alleles; `DP4=1,7,2,3` corresponds to 8 REF and 5 ALT observations across the two orientations. AC/AN is not AD/DP: the former is derived from genotypes, the latter from sequencing observations.

## 4. Variant statistics

```bash
# Generate variant statistics
bcftools stats results/variants/${SAMPLE}.vcf.gz \
    > results/variants/${SAMPLE}.stats.txt

# Display summary numbers
grep '^SN' results/variants/${SAMPLE}.stats.txt
```

```text
SN	0	number of samples:	1
SN	0	number of records:	14269
SN	0	number of no-ALTs:	0
SN	0	number of SNPs:	12765
SN	0	number of MNPs:	0
SN	0	number of indels:	1504
SN	0	number of others:	0
SN	0	number of multiallelic sites:	115
SN	0	number of multiallelic SNP sites:	9
```

| Category | Number |
| --- | ---: |
| Total records | 14,269 |
| SNP records | 12,765 |
| Indel records | 1,504 |
| MNP records | 0 |
| Multiallelic sites | 115 |
| Multiallelic SNP sites | 9 |

In this VCF, the SNP and indel counts sum to the total record count. The categories reported by `bcftools stats` are not necessarily disjoint in a general VCF: multiallelic counts, for example, must not be added to the total. A multiallelic site contains more than one ALT.

The first ten records are all heterozygous, but they are not necessarily representative of the rest of the VCF. The total variant count is not a direct measure of individual heterozygosity: we need the number of heterozygous genotypes and a denominator of callable sites, including invariant sites, using consistent quality criteria.

The VCF contains candidate calls rather than a final filtered dataset. A site absent from a variant-only VCF cannot automatically be interpreted as `0/0`. For comparisons across individuals, joint variant calling followed by appropriate filtering and quality checks is preferable.

## 5. Saving the results

```bash
# Locate the final files
ll results/variants/${SAMPLE}.vcf.gz*
ll results/variants/${SAMPLE}.stats.txt
ll results/alignment/${SAMPLE}.coverage.tsv
```

| File | Content |
| --- | --- |
| `${SAMPLE}.vcf.gz` | Compressed VCF |
| `${SAMPLE}.vcf.gz.tbi` | Tabix index |
| `${SAMPLE}.stats.txt` | Variant statistics |
| `${SAMPLE}.coverage.tsv` | Coverage statistics from module 08 |

In the VS Code Explorer, right-click the files and select **Download**. Keep the VCF and its index together; if needed, save the final BAM and its index and the QC reports as well.

Stop the Python server with `Ctrl+C` in the terminal where it is running. Stop the Codespace at the end of the session to stop compute resource usage. Delete it only after verifying that all required results have been saved.

This module concludes the workflow from FASTQ reads to genomic variants in an individual of *Capra aegagrus*. The targets are selected genomic regions, not the entire genome; population-level analyses have not yet been performed.

References: [BCFtools manual](https://samtools.github.io/bcftools/bcftools.html) · [VCF v4.2 specification](https://samtools.github.io/hts-specs/VCFv4.2.pdf).

---

[← 09 — Variant calling](../09_variant_calling/README.md) | [Tutorial index](../README.md)
