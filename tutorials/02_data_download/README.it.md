
# 02 — Download dei dati e del genoma di riferimento

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

I dati del laboratorio sono disponibili nella
[GitHub Release dataset-v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0).

Inizieremo analizzando un singolo individuo, `IRCA-F2-5026`.

## 1. Definizione delle variabili

Le variabili Bash permettono di definire gli identificativi
dei campioni, i percorsi dei file e le risorse computazionali,
rendendo i comandi facilmente riutilizzabili.

```bash
SAMPLE=IRCA-F2-5026    # Sample identifier
THREADS=2              # Number of CPUs

# Dataset download URL
BASE_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/dataset-v1.0

# Reference genome and paired-end FASTQ paths
REF=data/reference/goat.lab.fasta
R1=data/fastq/${SAMPLE}_R1.fastq.gz
R2=data/fastq/${SAMPLE}_R2.fastq.gz
```

Verificare il contenuto delle variabili:

```bash
echo "$SAMPLE"    # Display the sample identifier
echo "$R1"        # Display the R1 FASTQ path
echo "$R2"        # Display the R2 FASTQ path
```

```text
IRCA-F2-5026
data/fastq/IRCA-F2-5026_R1.fastq.gz
data/fastq/IRCA-F2-5026_R2.fastq.gz
```

Utilizzare lo stesso terminale Bash durante le analisi.
Se viene aperto un nuovo terminale, ridefinire le variabili.

## 2. Download delle reads paired-end

Nel sequenziamento paired-end, le due estremità di ciascun
frammento di DNA vengono sequenziate separatamente.
Le reads R1 e R2 sono conservate in due file FASTQ
con identificativi corrispondenti.

Utilizziamo [curl](https://curl.se/) per scaricare i dati.

```bash
mkdir -p data/fastq data/reference  # Create input directories

# Download paired-end FASTQ files
curl -fL "$BASE_URL/${SAMPLE}_R1.fastq.gz" -o "$R1"
curl -fL "$BASE_URL/${SAMPLE}_R2.fastq.gz" -o "$R2"

ll data/fastq/  # Inspect downloaded files
```

Principali parametri di `curl`:

| Parametro | Descrizione |
| --- | --- |
| `-f` | Segnala gli errori HTTP |
| `-L` | Segue i reindirizzamenti URL |
| `-o` | Specifica il file di output |

I due file FASTQ compressi occupano circa 28 MiB ciascuno.


## 3. Download del genoma di riferimento

La reference utilizzata nel laboratorio deriva dall'assembly
CHIR1.0 (`GCA_000317765.1`) del genoma della capra.

Comprende 39 regioni genomiche autosomiche, ciascuna costituita
da 100.000 bp centrali e 1.000 bp aggiuntivi per estremità,
per un totale di 3.978.000 bp.

```bash
# Download the reference genome and its FASTA index
curl -fL "$BASE_URL/goat.lab.fasta" -o "$REF"
curl -fL "$BASE_URL/goat.lab.fasta.fai" -o "${REF}.fai"

ll data/reference/  # Inspect downloaded files
```

<details>
<summary>Output di esempio — File della reference</summary>

```text
total 11M
drwxrwxrwx+ 2 mambauser root      4.0K Dec 10 12:49 .
drwxrwxrwx+ 5 mambauser root      4.0K Dec 10 12:18 ..
-rw-rw-rw-  1 mambauser root         0 Dec 10 12:18 .gitkeep
-rw-rw-rw-  1 mambauser mambauser 3.9M Dec 10 12:28 goat.lab.fasta
-rw-rw-rw-  1 mambauser mambauser 3.6K Dec 10 12:49 goat.lab.fasta.amb
-rw-rw-rw-  1 mambauser mambauser 1.6K Dec 10 12:49 goat.lab.fasta.ann
-rw-rw-rw-  1 mambauser mambauser 3.8M Dec 10 12:49 goat.lab.fasta.bwt
-rw-rw-rw-  1 mambauser mambauser 1.4K Dec 10 12:49 goat.lab.fasta.fai
-rw-rw-rw-  1 mambauser mambauser 972K Dec 10 12:49 goat.lab.fasta.pac
-rw-rw-rw-  1 mambauser mambauser 1.9M Dec 10 12:49 goat.lab.fasta.sa
```

In questa fase saranno presenti soltanto i file `.fasta`
e `.fai`, oltre al file nascosto `.gitkeep`.
Gli altri file sono indici generati da BWA nel modulo 06.

</details>

Esplorare il contenuto dei file:

```bash
head "$REF"       # Display the first lines of the FASTA file
cat "${REF}.fai"  # Display the FASTA index
```

<details>
<summary>Output — Sequenza FASTA</summary>

```text
>chr1_region2
GTTCAGTTGATGTTCAAGCCAAAGAATGACTGAATGGCGTTGGGTTTCAGGTCTTGGCAT
CTTCAGTGCACCTCTGGATGGCCAAGCTCTCCAAGTTTCTGATGTCCTGTCCCCTCTCTG
CCCTGCTGGAAAGAGGGTTGCGGGGAGGCGCTCTGAACTTTGTGTACACCTCTTGTTTCT
GTATTTCTCAGCCAGCCTTCCATTACTTTGAGCAGCTACTATTTACAACTCAGAGAATTC
TTTATTTATACAGCATTGGAGACTGTTTACCCATGTTGAACTAACATTAGTTTTCTTTAA
ATGTGCTTTTAAAATGAAGAGTGGCCATTTGTAACTTTAGGAACATAACAGCTGGAGTCA
TGATGTAAGCAAATATATACACCCTTAAATTTCTTTCCAAAGGCCCAGGAATGGGATTTT
CCTAGTTGACGTGTTACAAACCAGAACTTTGTACACTGGTAGAGGAAAGGAATATGGAAC
AAAATCAAACAAAAAACTTCTGGACATCTTAGAAGTTGTTTTGCAACACTGAGCAGGTAT
```

La prima riga, introdotta dal simbolo `>`, contiene
l'identificativo della sequenza. Le righe successive
contengono la sequenza nucleotidica.

</details>

<details>
<summary>Output — Indice FASTA (prime tre regioni)</summary>

```text
chr1_region2    102000  14      60      61
chr2_region1    102000  103728  60      61
chr3_region1    102000  207442  60      61
...
```

L'indice FAI contiene cinque colonne:

| Colonna | Descrizione |
| --- | --- |
| NAME | Identificativo della sequenza |
| LENGTH | Lunghezza della sequenza in bp |
| OFFSET | Posizione della prima base nel file, in byte |
| LINEBASES | Numero di basi per riga |
| LINEWIDTH | Numero di byte per riga, incluso il carattere di fine riga |

L'indice contiene complessivamente 39 righe,
una per ciascuna regione genomica.

</details>

| Formato | Contenuto |
| --- | --- |
| FASTA (`.fasta`) | Sequenze nucleotidiche di riferimento |
| FASTA index (`.fai`) | Informazioni per l'accesso diretto alle sequenze |

Le coordinate genomiche della reference ridotta sono relative
ai singoli segmenti, non ai cromosomi originali.

Per ulteriori dettagli, consultare la
[documentazione sulla preparazione del dataset](../../docs/dataset_preparation.md).


## 4. Verifica dell'integrità dei dati

Il checksum SHA256 permette di verificare che i file scaricati
siano identici a quelli originali, escludendo alterazioni
o errori durante il trasferimento.

```bash
# Select and verify checksums for the downloaded files
grep -E "data/fastq/${SAMPLE}_R[12]\.fastq\.gz$|data/reference/" \
    data/metadata/goats/SHA256SUMS \
    | sha256sum -c -
```

```text
data/fastq/IRCA-F2-5026_R1.fastq.gz: OK
data/fastq/IRCA-F2-5026_R2.fastq.gz: OK
data/reference/goat.lab.fasta: OK
data/reference/goat.lab.fasta.fai: OK
```

Tutti e quattro i file devono superare il controllo (`OK`).
In caso contrario, scaricare nuovamente il file interessato
prima di procedere con le analisi.

---

[← 01 — Linux e Bash](../01_linux_and_bash/README.it.md) | [Indice dei tutorial](../README.it.md) | [03 — Esplorazione dei FASTQ →](../03_fastq_exploration/README.it.md)
