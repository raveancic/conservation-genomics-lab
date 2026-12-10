# 02 — Download dei dati e del genoma di riferimento

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Scaricare e verificare le reads paired-end di un individuo e la reference ridotta.

**Software:** [curl](https://curl.se/) · [GitHub Releases](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0) · [GNU Bash](https://www.gnu.org/software/bash/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Imposta le variabili di analisi

**Perché?** Le variabili evitano di riscrivere i percorsi e rendono i comandi riutilizzabili. Tutti gli studenti usano lo stesso individuo in questa prima esercitazione. Mantieni aperto questo terminale; riesegui il blocco se cambi terminale.

```bash
SAMPLE=IRCA-F2-5026
THREADS=2
BASE_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/dataset-v1.0
REF=data/reference/goat.lab.fasta
R1=data/fastq/${SAMPLE}_R1.fastq.gz
R2=data/fastq/${SAMPLE}_R2.fastq.gz

echo "$SAMPLE"
echo "$R1"
echo "$R2"
```

## Azione 2 — Scarica R1 e R2

**Perché?** Il sequenziamento paired-end legge le estremità opposte di un frammento di libreria. R1 e R2 sono salvate separatamente, ma ordine e identificativi corrispondono. `curl -fL` segnala errori HTTP e segue i reindirizzamenti; `-o` indica il file di output.

```bash
mkdir -p data/fastq data/reference
curl -fL "$BASE_URL/${SAMPLE}_R1.fastq.gz" -o "$R1"
curl -fL "$BASE_URL/${SAMPLE}_R2.fastq.gz" -o "$R2"
ll data/fastq/
```

**Risultato atteso:** Due file FASTQ compressi, circa 28 MiB ciascuno.

## Azione 3 — Scarica ed esplora la reference

**Perché?** FASTA contiene le sequenze nucleotidiche; FAI indicizza nomi, lunghezze e offset nel file per l’accesso diretto. La reference didattica deriva da CHIR1.0 (GCA_000317765.1).

```bash
curl -fL "$BASE_URL/goat.lab.fasta" -o "$REF"
curl -fL "$BASE_URL/goat.lab.fasta.fai" -o "${REF}.fai"
ll data/reference/
head "$REF"
cat "${REF}.fai"
```

**Risultato atteso:** 39 segmenti di 102.000 bp (100.000 bp core e 1.000 bp aggiuntivi per estremità).

## Azione 4 — Verifica l’integrità

**Perché?** Le impronte SHA256 rilevano differenze fra i file scaricati e quelli preparati sull’HPC. Seleziona solo le voci relative al campione e alla reference scaricati.

```bash
grep -E "data/fastq/${SAMPLE}_R[12]\.fastq\.gz$|data/reference/" \
    data/metadata/goats/SHA256SUMS \
    | sha256sum -c -
```

**Risultato atteso:** Quattro righe terminanti in `OK`. Se un file non supera il controllo, scaricalo di nuovo prima di proseguire.

## Note e interpretazione

Le coordinate della reference ridotta sono locali ai segmenti rinominati, non ai cromosomi originali. Consulta la [preparazione del dataset](../../docs/dataset_preparation.md) per la provenienza.

---

[← Modulo precedente](../01_linux_and_bash/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../03_fastq_exploration/README.it.md)
