# 11 — Joint variant calling

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

The individual variant calling in module 09 identified variants in a single goat. We now use the alignments of all 12 individuals to infer variants and genotypes jointly in one multisample VCF.

Software: [SAMtools and BCFtools](https://www.htslib.org/). Run the commands from the project root in the main Codespace terminal, in the `base` environment. Reopen the Codespace used in modules 00–10.

Outputs shown in these three modules are from the reference dataset test run; results may differ slightly when using a locally generated BAM or a different software version. If a command fails, resolve the error before continuing.

## 1. Retrieve your sample

Update the repository to retrieve the new tutorials, scripts and metadata. Set `MY_GOAT` to the ID of the goat you analysed in the first laboratory session (here we use `IRCA-F2-5026` as an example). There is no need to repeat read alignment.

The `results/joint/` directory will also be used in modules 12 and 13. If it already contains results from an earlier analysis, rename it before starting a new run (e.g. `mv results/joint results/joint.previous`, choosing a destination that does not exist). Do not delete your original BAM in `results/alignment/`.

```bash
# Update the repository and define the laboratory variables
cd /workspaces/conservation-genomics-lab
git pull --ff-only

MY_GOAT=IRCA-F2-5026
REF=data/reference/goat.lab.fasta
ALIGNMENTS_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/alignments-v1.0

# Check the sample ID, reference and individual BAM
(
    set -euo pipefail
    awk -v sample="$MY_GOAT" 'NR>1 && $1==sample {n++} END {exit (n!=1)}' \
        data/metadata/goats/lab_samples.tsv
    test -s "$REF"
    test -s "${REF}.fai"
    test -s "results/alignment/${MY_GOAT}.marked.bam.bai"
    samtools quickcheck -v "results/alignment/${MY_GOAT}.marked.bam"
    echo "$MY_GOAT"
)
```

Your personal BAM is the coordinate-sorted, duplicate-marked alignment produced in module 07. We also retain its BAI index.

```bash
# Copy your own BAM and BAI into the joint analysis directory
mkdir -p results/joint/bam
cp "results/alignment/${MY_GOAT}.marked.bam" results/joint/bam/
cp "results/alignment/${MY_GOAT}.marked.bam.bai" results/joint/bam/
```

## 2. Download the other individuals' BAM files

The [alignments-v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/alignments-v1.0) release contains 12 processed BAM files, 12 BAI indexes and a checksum file. We download only the other 11 individuals: our own BAM directly contributes to the population analysis.

The loop reads sample IDs from `lab_samples.tsv`; `continue` skips our sample. Files are downloaded under a temporary `.part` name and renamed only when the download completes successfully.

```bash
# Download the remaining individuals
(
    set -euo pipefail

    while read -r SAMPLE_ID; do
        if [[ "$SAMPLE_ID" == "$MY_GOAT" ]]; then
            continue
        fi

        echo "Downloading $SAMPLE_ID"

        for EXT in bam bam.bai; do
            FILE="${SAMPLE_ID}.marked.${EXT}"

            curl -fsSL --retry 3 \
                "$ALIGNMENTS_URL/$FILE" \
                -o "results/joint/bam/${FILE}.part"

            mv "results/joint/bam/${FILE}.part" \
                "results/joint/bam/$FILE"
        done
    done < <(awk 'NR>1 {print $1}' data/metadata/goats/lab_samples.tsv)
)
```

## 3. Validate the alignments

Download the SHA256 manifest and check the 22 downloaded files. We exclude our personal BAM and its index from comparison against the release checksums: biologically equivalent BAM files can have different checksums, for instance due to header metadata.

```bash
# Download and verify release checksums
curl -fL "$ALIGNMENTS_URL/SHA256SUMS.alignments" \
    -o results/joint/bam/SHA256SUMS.alignments

(
    set -euo pipefail
    cd results/joint/bam

    awk -v sample="$MY_GOAT" \
        '$2 != sample".marked.bam" &&
         $2 != sample".marked.bam.bai"' \
        SHA256SUMS.alignments \
        | sha256sum -c -
)
```

All 22 downloaded files must report `OK`. Next, build the list of BAM files to provide to BCFtools. `samtools quickcheck` checks the header and end-of-file block; it does not fully validate every record.

```bash
# Check BAM integrity and create the input list
samtools quickcheck -v results/joint/bam/*.marked.bam
ls results/joint/bam/*.marked.bam > results/joint/bamlist.txt

cat results/joint/bamlist.txt
wc -l results/joint/bamlist.txt
du -sh results/joint/bam/
```

```text
results/joint/bam/IRCA-F2-5026.marked.bam
results/joint/bam/IRCA-F2-5064.marked.bam
results/joint/bam/IRCA-F3-0597.marked.bam
results/joint/bam/IRCA-F3-0600.marked.bam
results/joint/bam/IRCA-I11-0001.marked.bam
results/joint/bam/IRCA-I11-0002.marked.bam
results/joint/bam/IRCA-I11-0003.marked.bam
results/joint/bam/IRCA-I6-5237.marked.bam
results/joint/bam/IRCA-K12-0005.marked.bam
results/joint/bam/IRCA-K7-0009.marked.bam
results/joint/bam/IRCA-M12-0008.marked.bam
results/joint/bam/IRCA-M7-0652.marked.bam
12 results/joint/bamlist.txt
445M    results/joint/bam/
```

We also check that each BAM has an index, a sample ID (`SM`) matching its filename, and the same reference segments, in the same order and with the same lengths. BCFtools uses the read-group `SM` field to identify individuals.

```bash
# Validate BAM headers, indexes and sample IDs
(
    set -euo pipefail
    test "$(wc -l < results/joint/bamlist.txt)" -eq 12

    while IFS= read -r BAM; do
        SAMPLE_ID=$(basename "$BAM" .marked.bam)
        samtools quickcheck -v "$BAM"
        test -s "${BAM}.bai"

        SM=$(samtools view -H "$BAM" | awk -F '\t' '
            $1 == "@RG" {
                for (i=2; i<=NF; i++)
                    if ($i ~ /^SM:/) print substr($i,4)
            }' | sort -u)
        test "$SM" = "$SAMPLE_ID"

        diff <(cut -f 1,2 "${REF}.fai") \
             <(samtools view -H "$BAM" | awk -F '\t' '
                $1 == "@SQ" {
                    for (i=2; i<=NF; i++) {
                        if ($i ~ /^SN:/) sn=substr($i,4)
                        if ($i ~ /^LN:/) ln=substr($i,4)
                    }
                    print sn "\t" ln
                }')

        echo "$SAMPLE_ID OK"
    done < results/joint/bamlist.txt
)
```

<details>
<summary>Test output</summary>

```text
IRCA-F2-5026 OK
IRCA-F2-5064 OK
IRCA-F3-0597 OK
IRCA-F3-0600 OK
IRCA-I11-0001 OK
IRCA-I11-0002 OK
IRCA-I11-0003 OK
IRCA-I6-5237 OK
IRCA-K12-0005 OK
IRCA-K7-0009 OK
IRCA-M12-0008 OK
IRCA-M7-0652 OK
```

</details>

## 4. Joint variant calling

We use the same parameters as in module 09. The difference is `-b`, which provides `mpileup` with a list of BAM files. The program calculates genotype likelihoods for each individual; `call -m` uses a multiallelic inference model on the jointly analysed samples. `-v` retains variant sites in the dataset.

The analysis is restricted to the 39 core intervals (3.9 Mb), with minimum mapping and base qualities of 20. The default depth limit is 250 per input file. Individuals are treated as diploid.

```bash
# Perform joint variant calling
time (
    set -o pipefail

    bcftools mpileup \
        -Ou \
        -f "$REF" \
        -R data/metadata/goats/targets.core.lab.bed \
        -q 20 \
        -Q 20 \
        -a FORMAT/DP,FORMAT/AD \
        -b results/joint/bamlist.txt \
    | bcftools call \
        -mv \
        -Oz \
        -o results/joint/goats.joint.vcf.gz
)
```

```text
Note: none of --samples-file, --ploidy or --ploidy-file given, assuming all sites are diploid
[mpileup] 12 samples in 12 input files
[mpileup] maximum number of reads per input file set to -d 250

real    1m29.223s
user    1m29.464s
sys     0m1.035s
```

The test took approximately 89 seconds (90 seconds in the test using the manually produced BAM).

## 5. Explore the multisample VCF

Index the VCF and check the number of samples and records.

```bash
# Index the VCF and inspect sample IDs and variant count
bcftools index -t results/joint/goats.joint.vcf.gz
bcftools query -l results/joint/goats.joint.vcf.gz
bcftools query -l results/joint/goats.joint.vcf.gz | wc -l
bcftools index -n results/joint/goats.joint.vcf.gz
```

```text
IRCA-F2-5026
IRCA-F2-5064
IRCA-F3-0597
IRCA-F3-0600
IRCA-I11-0001
IRCA-I11-0002
IRCA-I11-0003
IRCA-I6-5237
IRCA-K12-0005
IRCA-K7-0009
IRCA-M12-0008
IRCA-M7-0652
12
40419
```

```bash
# Generate variant statistics
bcftools stats results/joint/goats.joint.vcf.gz \
    > results/joint/goats.joint.stats.txt

grep '^SN' results/joint/goats.joint.stats.txt
```

```text
SN      0       number of samples:      12
SN      0       number of records:      40419
SN      0       number of no-ALTs:      0
SN      0       number of SNPs: 37027
SN      0       number of MNPs: 0
SN      0       number of indels:       3392
SN      0       number of others:       0
SN      0       number of multiallelic sites:   1044
SN      0       number of multiallelic SNP sites:       218
```

Compared with the 14,269 records of the single individual `IRCA-F2-5026`, we now have 40,419 variant records in the shared dataset. Multiallelic sites are a subset of records, not an additional category to add to the total.

```bash
# Inspect genotypes of all individuals at the first variant sites
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT]\n' \
    results/joint/goats.joint.vcf.gz | head
```

<details>
<summary>Test output</summary>

```text
chr1_region2    1052    A       G       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1     0/0     0/0
chr1_region2    2684    G       T       0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    2769    G       A       0/0     1/1     1/1     0/1     0/0     ./.     0/0     0/0     0/0     0/0     0/1     1/1
chr1_region2    2779    C       T       0/1     0/0     0/0     0/0     0/0     ./.     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3451    T       G       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1
chr1_region2    3512    T       C       0/1     0/0     0/0     0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3516    T       C       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1     0/0     0/0
chr1_region2    3577    G       A       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1
chr1_region2    3608    G       A       0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3654    T       C       0/1     0/0     0/0     0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
```

</details>

The twelve genotype columns follow the order returned by `bcftools query -l`. At site `chr1_region2:2769` (REF=G, ALT=A):

| Sample | GT | Genotype |
|---|---|---|
| IRCA-F2-5026 | 0/0 | G/G |
| IRCA-F2-5064 | 1/1 | A/A |
| IRCA-F3-0600 | 0/1 | G/A |
| IRCA-I11-0002 | ./. | Missing |

Joint calling distinguishes a homozygous reference genotype (`0/0`) from a missing genotype (`./.`). Simply merging individual variant-only VCFs does not allow us to reliably interpret the absence of a record as `0/0`.

The VCF still contains candidate variants and genotypes, not a filtered dataset. In the next module we will select SNPs for population analysis.

---

[← Previous module](../10_variant_exploration/README.md) | [Tutorial index](../README.md) | [Next module →](../12_variant_filtering/README.md)
