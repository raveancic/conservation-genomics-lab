# 10 — Explore and summarise the VCF

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Inspect variant records, genotypes and allele-depth evidence; save the results.

**Software:** [BCFtools](https://www.htslib.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Index the VCF and check the sample

**Why?** A tabix index (`.tbi`) enables random access to the compressed VCF. Check the number of records and the sample label from the BAM read group.

```bash
bcftools index -t results/variants/${SAMPLE}.vcf.gz
bcftools index -n results/variants/${SAMPLE}.vcf.gz
bcftools query -l results/variants/${SAMPLE}.vcf.gz
```

**Expected result:** Pilot: 14,269 records; sample `IRCA-F2-5026`.

## Action 2 — Inspect the VCF structure

**Why?** The header defines reference segments and annotation fields. CHROM and POS identify the position (1-based); REF and ALT describe alleles; QUAL is variant quality; FILTER is filter status; INFO contains site annotations; FORMAT describes per-sample fields.

```bash
bcftools view -h results/variants/${SAMPLE}.vcf.gz
bcftools view -H results/variants/${SAMPLE}.vcf.gz | head
```

## Action 3 — Extract genotype evidence

**Why?** GT encodes the genotype (0 = REF, 1 = first ALT, 2 = second ALT, etc.; slash = unphased). DP is the sample depth used by the caller and AD contains depths for REF and each ALT in order. Missing alleles are represented by a dot.

```bash
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT\t%DP\t%AD]\n' \
    results/variants/${SAMPLE}.vcf.gz | head
```

**Expected result:** For a biallelic diploid site, 0/1 is heterozygous and 1/1 homozygous alternate. A 0/0 genotype is homozygous reference, although such invariant sites are generally absent from this single-sample variant-only VCF.

## Action 4 — Summarise variants

**Why?** Compute the number and types of variant records. Inspect the summary numbers (SN).

```bash
bcftools stats results/variants/${SAMPLE}.vcf.gz \
    > results/variants/${SAMPLE}.stats.txt
grep '^SN' results/variants/${SAMPLE}.stats.txt
```

**Expected result:** Pilot: 14,269 total records; 12,765 SNP records; 1,504 indel records; 115 multiallelic sites (including 9 multiallelic SNP sites). These are candidate variants, not a final filtered dataset.

## Action 5 — Save your work

**Why?** In the VS Code Explorer, right-click the desired output files and select Download. Save the VCF and its index, variant statistics and coverage table. Stop the Python server with Ctrl+C in its own terminal. Stop the Codespace when finished to avoid continued compute usage; delete it only after saving any files you need.

## Notes and interpretation

Questions: Which variants are heterozygous? How does AD support the genotype? Why are the VCF counts not a direct measure of heterozygosity? The reference consists of selected segments, not the complete genome, and no final filtering or population-level inference has been validated.

---

[← Previous module](../09_variant_calling/README.md) | [Tutorial index](../README.md)
