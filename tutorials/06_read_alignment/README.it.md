
# 06 — Allineamento delle reads con BWA

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Indicizzazione del genoma di riferimento

[BWA](https://github.com/lh3/bwa) (Burrows-Wheeler Aligner)
è un software per l'allineamento delle reads di sequenziamento
a un genoma di riferimento.

Prima dell'allineamento è necessario indicizzare la reference
per consentire una ricerca efficiente delle sequenze.

Verificare le variabili definite nel modulo 02:

```bash
echo "$SAMPLE"    # Sample identifier
echo "$THREADS"   # Number of threads
echo "$REF"       # Reference genome

ls -lh "$REF"     # Check the reference FASTA
```

Se le variabili sono vuote, ridefinirle seguendo
il [modulo 02](../02_data_download/README.it.md).

```bash
# Index the reference genome for BWA
time bwa index "$REF"

# Create the FASTA index
samtools faidx "$REF"

# Inspect the reference and index files
ll data/reference/
```

<details>
<summary>Output — Indicizzazione della reference</summary>

```text
[bwa_index] Pack FASTA... 0.03 sec
[bwa_index] Construct BWT for the packed sequence...
[bwa_index] 0.75 seconds elapse.
[bwa_index] Update BWT... 0.03 sec
[bwa_index] Pack forward-only FASTA... 0.02 sec
[bwa_index] Construct SA from BWT and Occ... 0.34 sec
[main] Version: 0.7.19-r1273
[main] CMD: bwa index data/reference/goat.lab.fasta
[main] Real time: 1.412 sec; CPU: 1.165 sec

real    0m1.585s
user    0m1.127s
sys     0m0.041s
```

</details>

File presenti nella directory della reference
(dimensioni osservate nel test):

```text
3.9M  goat.lab.fasta
3.6K  goat.lab.fasta.amb
1.6K  goat.lab.fasta.ann
3.8M  goat.lab.fasta.bwt
1.4K  goat.lab.fasta.fai
972K  goat.lab.fasta.pac
1.9M  goat.lab.fasta.sa
```

| Estensione | Contenuto |
| --- | --- |
| `.fasta` | Sequenze del genoma di riferimento |
| `.amb` | Informazioni sulle basi ambigue |
| `.ann` | Informazioni sulle sequenze della reference |
| `.bwt` | Burrows-Wheeler Transform |
| `.pac` | Sequenza della reference in formato compatto |
| `.sa` | Suffix array campionato |
| `.fai` | Indice FASTA per l'accesso diretto alle sequenze |

L'indice BWA permette di individuare efficientemente
le regioni della reference compatibili con le reads.

L'indice `.fai`, generato da SAMtools e già scaricato
nel modulo 02, permette invece di accedere direttamente
alle sequenze e agli intervalli del file FASTA.

## 2. Allineamento delle reads paired-end

BWA MEM utilizza la similarità di sequenza e le informazioni
relative alle coppie di reads per identificare gli
allineamenti più plausibili sul genoma di riferimento.

Utilizziamo i file FASTQ processati nel modulo 05.

```bash
# Align paired-end reads to the reference genome
time bwa mem \
    -t "$THREADS" \
    -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
    "$REF" \
    results/trimmed/${SAMPLE}_R1.trimmed.fastq.gz \
    results/trimmed/${SAMPLE}_R2.trimmed.fastq.gz \
    > results/alignment/${SAMPLE}.sam
```

| Parametro | Descrizione |
| --- | --- |
| `mem` | Algoritmo di allineamento BWA MEM |
| `-t` | Numero di thread |
| `-R` | Informazioni relative al read group |
| `$REF` | Genoma di riferimento |
| `>` | Redirezione dell'output in un file |
| `.sam` | File contenente i record di allineamento |

### Read group

Il read group permette di associare le reads
al campione e alla tecnologia di sequenziamento.

| Campo | Valore |
| --- | --- |
| `ID` | IRCA-F2-5026 |
| `SM` | IRCA-F2-5026 |
| `PL` | ILLUMINA |

Il campo `SM` (sample) sarà utilizzato durante
il variant calling per identificare l'individuo.

Le sequenze letterali `\t` separano i campi
del read group nell'argomento passato a BWA.

<details>
<summary>Output — Allineamento con BWA MEM (estratto)</summary>

```text
[M::bwa_idx_load_from_disk] read 0 ALT contigs
[M::process] read 202424 sequences (20000162 bp)...
[M::process] read 201502 sequences (20000054 bp)...
[M::mem_pestat] # candidate unique pairs for (FF, FR, RF, RR): (12, 85106, 3, 10)
...
[M::mem_pestat] analyzing insert size distribution for orientation FR...
[M::mem_pestat] (25, 50, 75) percentile: (291, 344, 403)
[M::mem_pestat] low and high boundaries for computing mean and std.dev: (67, 627)
[M::mem_pestat] mean and std.dev: (348.91, 84.01)
[M::mem_pestat] low and high boundaries for proper pairs: (1, 739)
...
[main] Version: 0.7.19-r1273
[main] Real time: 38.498 sec; CPU: 59.815 sec

real    0m38.511s
user    0m58.951s
sys     0m0.876s
```

</details>

### Orientamento e dimensione dei frammenti

BWA utilizza le informazioni ottenute dall'allineamento
delle coppie di reads per stimare il loro orientamento
e la distribuzione delle dimensioni dei frammenti.

Nel primo blocco di reads analizzato:

| Orientamento | Coppie candidate |
| --- | ---: |
| FF | 12 |
| FR | 85.106 |
| RF | 3 |
| RR | 10 |

L'orientamento FR (Forward-Reverse) è quello atteso
per una tipica libreria Illumina paired-end.

| Statistica FR | Valore |
| --- | ---: |
| 25° percentile | 291 bp |
| Mediana | 344 bp |
| 75° percentile | 403 bp |
| Media | 348,91 bp |
| Deviazione standard | 84,01 bp |

La dimensione media dei frammenti è di circa 349 bp,
mentre le reads hanno una lunghezza di circa 100 bp.

Nella maggior parte dei frammenti, quindi, R1 e R2
non si sovrappongono e la regione centrale del frammento
non viene direttamente sequenziata.

Questo spiega perché non abbiamo effettuato il merging
delle reads paired-end nel modulo 05.

## 3. Esplorazione dell'header del file SAM

SAM (Sequence Alignment/Map) è un formato testuale
standardizzato per rappresentare gli allineamenti
delle reads a una sequenza di riferimento.

Il file SAM è costituito da due componenti:

- Header: informazioni sulla reference, sul campione
  e sui software utilizzati.
- Alignment records: informazioni relative
  all'allineamento delle singole reads.

Utilizziamo [SAMtools](https://www.htslib.org/)
per esplorare il contenuto del file.

```bash
# Display the SAM header
samtools view -H results/alignment/${SAMPLE}.sam
```

<details>
<summary>Output — Header SAM</summary>

```text
@HD     VN:1.5  SO:unsorted     GO:query
@SQ     SN:chr1_region2 LN:102000
@SQ     SN:chr2_region1 LN:102000
@SQ     SN:chr3_region1 LN:102000
@SQ     SN:chr3_region2 LN:102000
@SQ     SN:chr4_region1 LN:102000
@SQ     SN:chr4_region2 LN:102000
@SQ     SN:chr5_region1 LN:102000
@SQ     SN:chr5_region2 LN:102000
@SQ     SN:chr6_region1 LN:102000
@SQ     SN:chr6_region2 LN:102000
@SQ     SN:chr7_region2 LN:102000
@SQ     SN:chr8_region1 LN:102000
@SQ     SN:chr8_region2 LN:102000
@SQ     SN:chr9_region2 LN:102000
@SQ     SN:chr10_region1        LN:102000
@SQ     SN:chr10_region2        LN:102000
@SQ     SN:chr11_region1        LN:102000
@SQ     SN:chr11_region2        LN:102000
@SQ     SN:chr12_region1        LN:102000
@SQ     SN:chr13_region1        LN:102000
@SQ     SN:chr13_region2        LN:102000
@SQ     SN:chr14_region1        LN:102000
@SQ     SN:chr14_region2        LN:102000
@SQ     SN:chr16_region1        LN:102000
@SQ     SN:chr16_region2        LN:102000
@SQ     SN:chr17_region1        LN:102000
@SQ     SN:chr19_region1        LN:102000
@SQ     SN:chr19_region2        LN:102000
@SQ     SN:chr20_region1        LN:102000
@SQ     SN:chr22_region1        LN:102000
@SQ     SN:chr22_region2        LN:102000
@SQ     SN:chr24_region2        LN:102000
@SQ     SN:chr25_region1        LN:102000
@SQ     SN:chr25_region2        LN:102000
@SQ     SN:chr26_region1        LN:102000
@SQ     SN:chr26_region2        LN:102000
@SQ     SN:chr27_region1        LN:102000
@SQ     SN:chr28_region1        LN:102000
@SQ     SN:chr28_region2        LN:102000
@RG     ID:IRCA-F2-5026 SM:IRCA-F2-5026 PL:ILLUMINA
@PG     ID:bwa  PN:bwa  VN:0.7.19-r1273 CL:bwa mem -t 2 -R @RG\tID:IRCA-F2-5026\tSM:IRCA-F2-5026\tPL:ILLUMINA data/reference/goat.lab.fasta results/trimmed/IRCA-F2-5026_R1.trimmed.fastq.gz results/trimmed/IRCA-F2-5026_R2.trimmed.fastq.gz
@PG     ID:samtools     PN:samtools     PP:bwa  VN:1.25 CL:samtools view -H results/alignment/IRCA-F2-5026.sam
```

</details>

| Campo | Descrizione |
| --- | --- |
| `@HD` | Informazioni generali e ordinamento del file |
| `@SQ` | Sequenze della reference e relative lunghezze |
| `@RG` | Read group |
| `@PG` | Programmi utilizzati per generare o processare il file |

Il campo `SO:unsorted` indica che gli allineamenti
non sono ancora ordinati per coordinate genomiche.

La reference contiene 39 segmenti di 102.000 bp ciascuno,
per una lunghezza complessiva di 3.978.000 bp.

### Verifica del read group

```bash
# Extract read group information
samtools view -H results/alignment/${SAMPLE}.sam | grep '^@RG'
```

Output:

```text
@RG     ID:IRCA-F2-5026 SM:IRCA-F2-5026 PL:ILLUMINA
```

## 4. Esplorazione dei record di allineamento

```bash
# Display the first five alignment records
samtools view results/alignment/${SAMPLE}.sam | head -n 5
```

Ogni record SAM contiene 11 campi obbligatori,
seguiti da eventuali campi opzionali (TAG).

| Campo | Descrizione |
| --- | --- |
| `QNAME` | Identificativo della read |
| `FLAG` | Informazioni codificate sull'allineamento |
| `RNAME` | Nome della sequenza di riferimento |
| `POS` | Posizione iniziale dell'allineamento, a partire da 1 |
| `MAPQ` | Mapping quality |
| `CIGAR` | Descrizione dell'allineamento |
| `RNEXT` | Sequenza di riferimento del mate |
| `PNEXT` | Posizione iniziale del mate |
| `TLEN` | Lunghezza del frammento osservata sull'allineamento |
| `SEQ` | Sequenza nucleotidica |
| `QUAL` | Qualità delle singole basi |

I primi sei campi dei cinque record osservati
sono riportati nella tabella seguente.

| QNAME | FLAG | RNAME | POS | MAPQ | CIGAR |
| --- | ---: | --- | ---: | ---: | --- |
| ERR340344.123 | 99 | chr22_region2 | 45209 | 60 | 101M |
| ERR340344.123 | 147 | chr22_region2 | 45645 | 60 | 101M |
| ERR340344.3666 | 83 | chr24_region2 | 48560 | 60 | 52M |
| ERR340344.3666 | 163 | chr24_region2 | 48334 | 60 | 93M |
| ERR340344.3683 | 83 | chr25_region2 | 18031 | 60 | 101M |

### Interpretazione di una coppia di reads

Consideriamo le prime due reads, appartenenti
allo stesso frammento di DNA: `ERR340344.123`.

| Campo | R1 | R2 |
| --- | --- | --- |
| FLAG | 99 | 147 |
| RNAME | chr22_region2 | chr22_region2 |
| POS | 45209 | 45645 |
| MAPQ | 60 | 60 |
| CIGAR | 101M | 101M |
| RNEXT | = | = |
| PNEXT | 45645 | 45209 |
| TLEN | 537 | -537 |
| NM | 0 | 0 |

- I FLAG 99 e 147 identificano una coppia propriamente
  appaiata secondo BWA, con R1 sul filamento forward
  e R2 sul filamento reverse.
- MAPQ 60 indica un'elevata affidabilità
  della posizione di allineamento stimata da BWA.
- CIGAR `101M` indica 101 basi allineate,
  che possono corrispondere a match o mismatch.
- Il TAG `NM:i:0` indica l'assenza di differenze
  rispetto alla reference nell'allineamento.
- Il simbolo `=` in RNEXT indica che il mate
  è allineato alla stessa sequenza di riferimento.

La lunghezza del frammento è:

```
45645 + 101 - 45209 = 537 bp
```

Il segno di TLEN distingue il record più a sinistra
da quello più a destra sulla reference.

### Mapping quality e base quality

MAPQ e QUAL rappresentano due informazioni differenti:

- MAPQ: affidabilità della posizione di allineamento
  della read sulla reference.
- QUAL: affidabilità dell'identificazione dei singoli
  nucleotidi durante il sequenziamento.

Una read può contenere basi di elevata qualità
ma essere allineata ambiguamente in una regione ripetuta.

## 5. Conversione da SAM a BAM

BAM (Binary Alignment/Map) è la rappresentazione
binaria compressa del formato SAM.

La conversione conserva le informazioni di allineamento
riducendo lo spazio occupato.

```bash
# Convert SAM to BAM
time samtools view -b \
    -o results/alignment/${SAMPLE}.bam \
    results/alignment/${SAMPLE}.sam

# Inspect the alignment files
ll results/alignment/
```

| Parametro | Descrizione |
| --- | --- |
| `view` | Visualizzazione o conversione degli allineamenti |
| `-b` | Output in formato BAM |
| `-o` | Nome del file di output |

Output — tempo di esecuzione:

```text
real    0m5.586s
user    0m3.875s
sys     0m0.153s
```

Dimensioni dei file osservate nel test:

```text
205M  IRCA-F2-5026.sam
 67M  IRCA-F2-5026.bam
```

| Formato | Dimensione |
| --- | ---: |
| SAM | 205 MiB |
| BAM | 67 MiB |
| Riduzione dello spazio occupato | circa 67% |


### Esplorazione del file BAM

Sebbene BAM sia un formato binario compresso,
SAMtools permette di visualizzarne il contenuto
in formato SAM, senza decomprimere l'intero file su disco.

```bash
# Display the BAM header
samtools view -H results/alignment/${SAMPLE}.bam

# Display the first five alignment records
samtools view results/alignment/${SAMPLE}.bam | head -n 5
```

<details>
<summary>Output — Header BAM (estratto)</summary>

```text
@HD     VN:1.5  SO:unsorted     GO:query
@SQ     SN:chr1_region2 LN:102000
@SQ     SN:chr2_region1 LN:102000
@SQ     SN:chr3_region1 LN:102000
...
@SQ     SN:chr28_region2        LN:102000
@RG     ID:IRCA-F2-5026 SM:IRCA-F2-5026 PL:ILLUMINA
@PG     ID:bwa  PN:bwa  VN:0.7.19-r1273 CL:bwa mem -t 2 -R @RG\tID:IRCA-F2-5026\tSM:IRCA-F2-5026\tPL:ILLUMINA data/reference/goat.lab.fasta results/trimmed/IRCA-F2-5026_R1.trimmed.fastq.gz results/trimmed/IRCA-F2-5026_R2.trimmed.fastq.gz
@PG     ID:samtools     PN:samtools     PP:bwa  VN:1.25 CL:samtools view -b -o results/alignment/IRCA-F2-5026.bam results/alignment/IRCA-F2-5026.sam
@PG     ID:samtools.1   PN:samtools     PP:samtools     VN:1.25 CL:samtools view -H results/alignment/IRCA-F2-5026.bam
```

</details>

<details>
<summary>Output — Primi cinque record (primi nove campi)</summary>

```text
ERR340344.123    99   chr22_region2   45209   60   101M   =   45645    537
ERR340344.123   147   chr22_region2   45645   60   101M   =   45209   -537
ERR340344.3666   83   chr24_region2   48560   60    52M   =   48334   -278
ERR340344.3666  163   chr24_region2   48334   60    93M   =   48560    278
ERR340344.3683   83   chr25_region2   18031   60   101M   =   17864   -268
```

</details>

Confrontando questi risultati con quelli del file SAM,
possiamo osservare che:

- Le sequenze di riferimento (`@SQ`) e il read group (`@RG`)
  sono rimasti invariati.
- Gli allineamenti conservano le stesse coordinate,
  FLAG, MAPQ, CIGAR e informazioni relative ai mate.
- Le sequenze nucleotidiche, le qualità delle basi
  e i TAG opzionali sono conservati.
- Le righe `@PG` documentano i programmi e i comandi
  utilizzati, inclusa la conversione da SAM a BAM.

SAM e BAM rappresentano quindi le stesse informazioni
di allineamento, ma utilizzano modalità di memorizzazione
differenti.

Il campo `SO:unsorted` indica che il file BAM
non è ancora ordinato per coordinate genomiche.


Nel prossimo modulo verrà processato per correggere
le informazioni relative ai mate, ordinare gli allineamenti,
identificare i duplicati e generare l'indice BAM.

L'allineamento è stato effettuato utilizzando una reference
ridotta. Eventuali posizioni alternative presenti nel resto
del genoma non sono disponibili a BWA. La mapping quality
deve quindi essere interpretata in relazione alla reference
utilizzata.

---

[← 05 — Trimming e confronto della qualità](../05_read_trimming/README.it.md) | [Indice dei tutorial](../README.it.md) | [06 → 07 — Processamento dei BAM](../07_bam_processing/README.it.md)
