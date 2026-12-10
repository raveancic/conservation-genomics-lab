
# 00 — Introduzione a GitHub Codespaces

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Creazione del Codespace

Accedere a [GitHub](https://github.com/) e aprire il repository
[Conservation Genomics Lab](https://github.com/raveancic/conservation-genomics-lab).

Selezionare **Code → Codespaces → Create codespace on main**.

Se richiesto, scegliere una macchina con 2 CPU.

GitHub Codespaces mette a disposizione un ambiente Linux indipendente
con tutti i software bioinformatici già installati.
Non è necessario installare software sul proprio computer
né creare una copia (fork) del repository.

## 2. Apertura del terminale

In Visual Studio Code, selezionare **Terminal → New Terminal**.

```bash
pwd     # Display the current working directory
nproc   # Check the number of available CPUs
```

La directory di lavoro dovrebbe essere:

`/workspaces/conservation-genomics-lab`

## 3. Verifica dell'ambiente software

```bash
# Locate the software required for the laboratory
for TOOL in fastqc multiqc fastp bwa samtools bcftools seqkit python Rscript; do
    command -v "$TOOL"
done
```

I software sono installati nell'ambiente Conda
e disponibili in `/opt/conda/bin/`.

Utilizzare lo stesso terminale Bash durante il laboratorio
per mantenere le variabili definite nel corso delle analisi.

## 4. Il dataset

Analizzeremo dati di sequenziamento pubblicamente disponibili
di capre selvatiche iraniane (*Capra aegagrus*).

- **12 individui**
- **24 file FASTQ paired-end**
- **39 regioni genomiche autosomiche**
- **3,978 Mb di sequenza genomica di riferimento**

Fonte: ENA / NextGen —
[Alberto et al., 2018, Nature Communications](https://doi.org/10.1038/s41467-018-03206-y).

---

[← Indice dei tutorial](../README.it.md) | [01 — Linux e Bash →](../01_linux_and_bash/README.it.md)
