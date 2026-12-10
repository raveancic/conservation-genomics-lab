# 03 — Esplorazione dei file FASTQ

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Comprendere le sequenze delle reads, la qualità delle basi e le statistiche del sequenziamento.

**Software:** [GNU Bash](https://www.gnu.org/software/bash/) · [SeqKit](https://bioinf.shenwei.me/seqkit/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Esplora le prime due reads

**Perché?** `zcat` legge il testo decompresso; `|` lo passa a `head`, che visualizza le prime otto righe. Un record FASTQ standard di quattro righe contiene identificativo (`@`), sequenza, separatore (`+`) e qualità delle basi.

```bash
zcat "$R1" | head -n 8
zcat "$R2" | head -n 8
```

**Risultato atteso:** Confronta gli identificativi nei due file: le reads corrispondenti appartengono alla stessa coppia.

## Azione 2 — Conta le reads e calcola le statistiche

**Perché?** Conta le righe e dividi per quattro per questi record di quattro righe, poi usa SeqKit per statistiche dettagliate.

```bash
zcat "$R1" | wc -l
zcat "$R1" | awk 'END {print NR/4}'
seqkit stats -a "$R1" "$R2"
```

**Risultato atteso:** Entrambi i file dovrebbero contenere 318.552 reads nel campione di esempio. Osserva `num_seqs`, `sum_len`, `avg_len`, `min_len`, `max_len`, `Q20(%)`, `Q30(%)` e `GC(%)`.

## Azione 3 — Crea le directory dei risultati

**Perché?** Mantieni separati input e risultati. `mkdir -p` crea le directory superiori mancanti e non genera errori se esistono già.

```bash
mkdir -p results/qc/raw \
         results/qc/trimmed \
         results/trimmed \
         results/alignment \
         results/variants
tree -L 3 results/
```

## Note e interpretazione

Punteggio Phred: Q = −10 log10(P_errore). Q20 corrisponde a una probabilità di errore stimata dell’1%; Q30 allo 0,1%; Q40 allo 0,01%. Nel FASTQ Phred+33, `5`, `?` e `I` codificano rispettivamente Q20, Q30 e Q40. Domanda: perché a ogni nucleotide corrisponde un carattere di qualità?

---

[← Modulo precedente](../02_data_download/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../04_quality_control/README.it.md)
