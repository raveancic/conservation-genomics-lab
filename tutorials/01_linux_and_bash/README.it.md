# 01 — Linux e il terminale Bash

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Navigare nel filesystem ed esplorare i metadati dei campioni.

**Software:** [GNU Bash](https://www.gnu.org/software/bash/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Identifica il tuo ambiente

**Perché?** Identifica l’utente, la macchina remota e la directory corrente.

```bash
whoami
hostname
pwd
```

**Risultato atteso:** `mambauser`, un hostname di Codespaces e il percorso del progetto.

## Azione 2 — Elenca file e naviga

**Perché?** `ls` elenca i file; `ll` è un alias di `ls -alh`; `tree -L 2` mostra due livelli della gerarchia. `cd` cambia directory e `..` indica la directory superiore.

```bash
ls
ll
tree -L 2
cd data
ll
cd ..
pwd
```

**Risultato atteso:** Torna alla radice del progetto prima di continuare. `data/` contiene input e metadati; `results/` conterrà i risultati.

## Azione 3 — Esplora i metadati

**Perché?** Leggi la tabella TSV e poi allinea le colonne separate da tabulazioni. Ogni riga associa un individuo a un accession ENA e ai due nomi dei file FASTQ.

```bash
cat data/metadata/goats/lab_samples.tsv
column -t -s $'\t' data/metadata/goats/lab_samples.tsv
```

**Risultato atteso:** 12 individui; il campione di esempio è `IRCA-F2-5026` (`ERR340344`).

## Note e interpretazione

Domanda: qual è la differenza tra un percorso assoluto e uno relativo? In quale directory sono contenuti gli identificativi dei campioni?

---

[← Modulo precedente](../00_getting_started/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../02_data_download/README.it.md)
