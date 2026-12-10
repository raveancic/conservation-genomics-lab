# Conservation Genomics Lab

Preparation of a reduced, real whole-genome sequencing
dataset for a university-level Conservation Genetics lab.

## Teaching objectives

Students will analyse paired-end Illumina sequencing data
using GitHub Codespaces:

FASTQ QC -> trimming -> alignment -> duplicate handling
-> variant calling -> SNP filtering -> PCA

Repository:
https://github.com/raveancic/conservation-genomics-lab

## Dataset

- Species: Capra aegagrus (wild bezoar goat).
- Geographic origin: Iran.
- Project: NextGen.
- Data repository: European Nucleotide Archive (ENA).
- Reference assembly: CHIR1.0 (GCA_000317765.1).
- Related publication: Alberto et al. (2018),
  Convergent genomic signatures of domestication in sheep
  and goats.
  https://doi.org/10.1038/s41467-018-03206-y

Twelve wild individuals were selected based on the
smallest available BAM file sizes, independently of
genotypes, genetic diversity and population structure.

| Sample | ENA run |
|---|---|
| IRCA-F2-5026 | ERR340344 |
| IRCA-F2-5064 | ERR340343 |
| IRCA-F3-0597 | ERR340336 |
| IRCA-F3-0600 | ERR340342 |
| IRCA-I11-0001 | ERR340333 |
| IRCA-I11-0002 | ERR340329 |
| IRCA-I11-0003 | ERR340341 |
| IRCA-I6-5237 | ERR340331 |
| IRCA-K12-0005 | ERR340335 |
| IRCA-K7-0009 | ERR340338 |
| IRCA-M12-0008 | ERR340348 |
| IRCA-M7-0652 | ERR340328 |

Each individual has one paired-end sequencing run.

## Computing environment

Dataset preparation: Human Technopole HPC, Slurm (cpuq).
Student analyses: GitHub Codespaces, Docker, Micromamba.

HPC software:

- SAMtools 1.18
- SeqKit 2.8.2
- FastQC 0.11.9
- fastp 0.23.2

The Codespaces environment has been built and tested.
The complete teaching workflow remains to be validated.

## Directory structure

    conservation-genomics-lab/
    |-- README.md
    |-- bam/          # Original BAM and BAI files
    |-- raw_fastq/    # Original ENA FASTQ files
    |-- metadata/     # Accessions, manifests, checksums
    |   `-- ena/      # ENA run metadata
    |-- reference/    # Full and reduced reference
    |-- regions/      # BED files and regional statistics
    |-- read_ids/     # Selected read identifiers
    |-- subset_bam/   # Regional alignments
    |-- subset_fastq/ # Reduced teaching FASTQ files
    |-- qc/           # Quality control reports
    |-- scripts/      # Data preparation scripts
    `-- logs/         # Slurm and download logs

Large BAM and FASTQ files are stored in /project/ham/.
Symbolic links provide access from the project directory
under /group/soranzo/.

## 1. BAM acquisition

Published BAM files were identified from the NextGen
ENA file index and sample metadata.

Files:
- metadata/file.ena.index
- metadata/capra.sample_index
- metadata/wild_goats_bams.tsv
- metadata/selected_bams.tsv

The selected BAM manifest contains:
sample, FTP URL, expected bytes and MD5 checksum.

Scripts:
- scripts/download_one_bam.sh
- scripts/download_bams.sbatch

Downloads use resumable FTP transfers. Each BAM is
validated against the official file size and MD5
checksum, followed by samtools quickcheck.

All 12 BAM downloads were completed on 2026-12-07.

## 2. Duplicate preservation

Inspection of the published BAM processing history
confirmed that duplicates were marked rather than removed.

Relevant original processing settings:

    MarkDuplicates REMOVE_DUPLICATES=false
    bam squeeze --keepDups

Duplicate-flagged alignments were also observed directly.

Duplicate reads must be retained during dataset preparation
so that students can identify them after realignment.

## 3. BAM indexing

Generate BAI indexes locally using SAMtools.

    sbatch scripts/index_bams.sbatch

The script validates BAM size and integrity, skips
existing indexes and generates per-sample idxstats files.

Pilot BAM index completed on 2026-12-07.
Full indexing array submitted on 2026-12-09.
Slurm job: 46772306.

## 4. Reference genome

The exact reference recorded in the original BAM
headers was downloaded from NextGen:

    goat.chir1_0.GCA_000317765_1.fasta.gz

Source:
ftp://ftp.ebi.ac.uk/pub/databases/nextgen/resources/reference_assemblies/

Script:
- scripts/download_reference.sbatch

Reference validation:

- FASTA decompression.
- FASTA indexing with samtools faidx.
- Sequence dictionary generation with samtools dict.
- Comparison of sequence names, lengths and MD5 checksums
  against the complete pilot BAM sequence dictionary.

Result: identical sequence dictionaries.

## 5. FASTQ acquisition

Read groups were extracted from all BAM headers using:

    samtools view -H

Output:
- metadata/bam_read_groups.tsv

ENA-standardised FASTQ metadata were retrieved using
the ENA Portal API search endpoint.

Scripts:
- scripts/get_fastq_metadata.sh
- scripts/build_fastq_manifest.py
- scripts/download_fastq_pilot.sbatch
- scripts/download_fastq.sbatch

Metadata and manifests:
- metadata/ena/ERR*.tsv
- metadata/selected_fastq.tsv

Manifest columns:
sample, run, mate, HTTP URL, bytes and MD5.

The FASTQ manifest contains 12 paired-end runs,
24 FASTQ files and 250.64 GB of compressed data.

Downloads use HTTP with resume support.
Files are renamed from .part only after successful
size and MD5 validation.

Pilot: IRCA-F2-5026 (ERR340344).
Both FASTQ files completed and validated on 2026-12-07.

Remaining 22 FASTQ files (220.71 GB):

    sbatch --array=3-24%3 scripts/download_fastq.sbatch

Submitted on 2026-12-09.
Slurm job: 46772362.

## 6. Preliminary FASTQ quality control

The first 1,000,000 reads from each pilot mate file
were extracted using SeqKit and analysed using FastQC.

| Metric | R1 | R2 |
|---|---:|---:|
| Reads | 1000000 | 1000000 |
| Minimum length (bp) | 30 | 30 |
| Maximum length (bp) | 101 | 101 |
| Mean length (bp) | 99.0 | 98.2 |
| Q30 (%) | 93.02 | 92.56 |
| GC (%) | 42.46 | 42.46 |
| Illumina adapter (%) | 0.0038 | 0.0037 |

FastQC warnings:
- Per sequence GC content.
- Sequence length distribution.

All other modules passed.

The original submitted filenames contain "_clean".
Variable read lengths and negligible adapter content
suggest preprocessing before deposition. The exact
original preprocessing procedure remains unconfirmed.

No additional trimming has been performed.

Reports: qc/pilot/

## 7. Candidate genomic regions

Two 100-kb windows were selected on each of the
29 autosomes, centred at 25% and 75% of chromosome length.

Total: 58 candidate windows, 5.8 Mb.

Files:
- regions/candidates.bed
- regions/candidates.regions.txt
- reference/candidates.fasta
- regions/candidates.sequence_stats.tsv

Coordinate conventions:
- BED: zero-based, half-open.
- SAMtools: one-based, inclusive.

Ambiguous reference bases:

- 1 window with 0%.
- 5 windows with <=1%.
- 39 windows with <=5%.

## 8. Regional coverage

Coverage was assessed in the pilot BAM using
SAMtools coverage.

Settings:

- Minimum MAPQ: 20.
- Minimum base quality: 20.
- Exclude unmapped, secondary, supplementary,
  QC-failed and duplicate alignments.

Duplicates were excluded only for coverage assessment.

Script:
- scripts/check_candidate_regions.sbatch

Output:
- regions/IRCA-F2-5026.candidates.coverage.tsv

Results:
- Typical mean depth: 10-12x.
- Typical mean MAPQ: 58-60.
- All windows passed the preliminary minimum thresholds:
  80% covered bases, 5x depth and mean MAPQ 30.
- Two windows showed elevated depth (42x and 56x).

No additional depth-based exclusion is planned.

## 9. Reduced reference (planned)

Retain the 39 windows containing <=5% ambiguous bases.

Add 1-kb flanking sequence at both ends of each window.

- Core sequence: 3,900,000 bp.
- Padded reference: 3,978,000 bp.
- Number of contigs: 39.

Each window will remain a separate FASTA contig.

Expected files:
- regions/targets.bed
- regions/targets.padded.bed
- reference/goat.lab.fasta

## 10. Regional FASTQ extraction (planned)

1. Identify reads overlapping the selected genomic regions
   using indexed original BAM files.
2. Retain duplicate-flagged reads.
3. Extract unique read identifiers.
4. Recover both mates from the ENA FASTQ files.
5. Validate identifier correspondence and mate synchronisation.
6. Preserve deposited sequences and quality scores.
7. Test the complete workflow on the pilot sample.
8. Repeat for all remaining individuals.

No new trimming or sequence modification is performed
during teaching dataset preparation.

## Scientific integrity and limitations

All source sequences originate from publicly deposited
experimental sequencing data.

No synthetic reads, artificial adapters, modified
genotypes or engineered population structure are used.

Samples were selected by BAM file size.
Regions were selected using positional and technical
criteria, not SNP variation or PCA results.

The reduced dataset is not a representative whole-genome
population survey. Regional read selection and alignment
against a reduced reference may introduce ascertainment
and mapping biases.

The correspondence between BAM read identifiers and
complete ENA FASTQ records remains to be validated.

## Progress — 2026-12-09

- [x] GitHub repository
- [x] Codespaces environment
- [x] Sample selection
- [x] Download and validation of all 12 BAM files
- [x] Reference download and validation
- [x] Pilot BAM index
- [x] Pilot FASTQ download and validation
- [x] Preliminary FastQC
- [x] Candidate genomic windows
- [x] Regional coverage assessment
- [x] FASTQ metadata and download manifest
- [x] Full BAM indexing array submitted
- [x] Remaining FASTQ download array submitted
- [x] All BAM indexes completed
- [x] All FASTQ downloads completed
- [x] Final BED files
- [x] Reduced reference
- [x] Pilot regional FASTQ extraction
- [ ] Pilot workflow validation
- [x] All sample regional FASTQ extraction
- [ ] Final teaching dataset publication

## Update - 2026-12-10

All 12 BAM indexes and 24 original ENA FASTQ files
are complete.

Dataset preparation scripts:
- scripts/build_lab_reference.sh
- scripts/subset_fastq.sbatch

The reduced reference contains 39 contigs of 102000 bp,
for a total length of 3978000 bp.

All 12 regional FASTQ extraction jobs completed
successfully (Slurm array 46818846).

Validation confirmed exact recovery of selected read
identifiers, absence of repeated IDs and identical
mate ordering.

Final dataset:
- 12 individuals
- 24 paired-end FASTQ files
- Reduced reference and FASTA index
- Original and reduced genomic coordinates
- Sample metadata
- SHA256 checksums

The complete FASTQ-to-VCF teaching workflow remains
to be tested in GitHub Codespaces.
