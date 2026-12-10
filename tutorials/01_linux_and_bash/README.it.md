
# 01 — Linux e il terminale Bash

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Identificazione dell'ambiente di lavoro

```bash
whoami      # Display the current username
hostname    # Display the hostname of the remote machine
pwd         # Display the current working directory
```

La directory di lavoro dovrebbe essere:

```text
/workspaces/conservation-genomics-lab
```

## 2. Esplorazione del filesystem

```bash
ls          # List files and directories
ll          # List files with detailed information
tree -L 2   # Display the directory structure up to two levels
```

`ll` è un alias di `ls -alh`, che mostra anche i file nascosti,
i permessi e le dimensioni in un formato facilmente leggibile.

<details>
<summary>Output di esempio — Struttura del progetto</summary>

```text
.
├── README.it.md
├── README.md
├── data
│   ├── fastq
│   ├── metadata
│   └── reference
├── docs
│   ├── dataset_preparation.md
│   └── preparation_scripts
├── results
│   ├── alignment
│   ├── qc
│   ├── trimmed
│   └── variants
├── scripts
└── tutorials
```

La struttura si riferisce al progetto durante le analisi.
Alcune directory verranno create nei moduli successivi.

</details>

## 3. Navigazione tra le directory

```bash
cd data     # Move into the data directory
ll          # List the directory contents
cd ..       # Move back to the parent directory
pwd         # Check the current working directory
```

Un percorso assoluto parte dalla radice del filesystem (`/`),
mentre un percorso relativo parte dalla directory corrente.

Le principali directory del progetto sono:

- `data/` — dati e metadati
- `docs/` — documentazione tecnica
- `scripts/` — script bioinformatici
- `tutorials/` — istruzioni del laboratorio
- `results/` — risultati delle analisi

Eseguire i comandi successivi dalla radice del progetto.

## 4. Esplorazione dei metadati

```bash
cat data/metadata/goats/lab_samples.tsv  # Display the sample metadata

# Format the tab-separated file into aligned columns
column -t -s $'\t' data/metadata/goats/lab_samples.tsv
```

<details>
<summary>Output — Metadati dei 12 individui</summary>

```text
sample         run_accession  xR1                         R2
IRCA-F2-5026   ERR340344      IRCA-F2-5026_R1.fastq.gz   IRCA-F2-5026_R2.fastq.gz
IRCA-F2-5064   ERR340343      IRCA-F2-5064_R1.fastq.gz   IRCA-F2-5064_R2.fastq.gz
IRCA-F3-0597   ERR340336      IRCA-F3-0597_R1.fastq.gz   IRCA-F3-0597_R2.fastq.gz
IRCA-F3-0600   ERR340342      IRCA-F3-0600_R1.fastq.gz   IRCA-F3-0600_R2.fastq.gz
IRCA-I11-0001  ERR340333      IRCA-I11-0001_R1.fastq.gz  IRCA-I11-0001_R2.fastq.gz
IRCA-I11-0002  ERR340329      IRCA-I11-0002_R1.fastq.gz  IRCA-I11-0002_R2.fastq.gz
IRCA-I11-0003  ERR340341      IRCA-I11-0003_R1.fastq.gz  IRCA-I11-0003_R2.fastq.gz
IRCA-I6-5237   ERR340331      IRCA-I6-5237_R1.fastq.gz   IRCA-I6-5237_R2.fastq.gz
IRCA-K12-0005  ERR340335      IRCA-K12-0005_R1.fastq.gz  IRCA-K12-0005_R2.fastq.gz
IRCA-K7-0009   ERR340338      IRCA-K7-0009_R1.fastq.gz   IRCA-K7-0009_R2.fastq.gz
IRCA-M12-0008  ERR340348      IRCA-M12-0008_R1.fastq.gz  IRCA-M12-0008_R2.fastq.gz
IRCA-M7-0652   ERR340328      IRCA-M7-0652_R1.fastq.gz   IRCA-M7-0652_R2.fastq.gz
```

</details>

Il file TSV (Tab-Separated Values) contiene quattro colonne:

| Colonna | Descrizione |
| --- | --- |
| `sample` | Identificativo del campione biologico |
| `run_accession` | Identificativo del run di sequenziamento in ENA |
| `R1` | Nome del file FASTQ forward |
| `R2` | Nome del file FASTQ reverse |

Inizieremo le analisi dall'individuo **IRCA-F2-5026**,
corrispondente all'accession [ERR340344](https://www.ebi.ac.uk/ena/browser/view/ERR340344).

---

[← 00 — GitHub Codespaces](../00_getting_started/README.it.md) | [Indice dei tutorial](../README.it.md) | [02 — Download dei dati →](../02_data_download/README.it.md)
