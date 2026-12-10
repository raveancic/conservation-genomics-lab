# 05 — Trimming e confronto della qualità

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Processare le reads paired-end e confrontare la qualità prima e dopo il trattamento.

**Software:** [fastp](https://github.com/OpenGene/fastp) · [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) · [SeqKit](https://bioinf.shenwei.me/seqkit/) · [MultiQC](https://multiqc.info/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Esegui fastp

**Perché?** Rimuovi eventuali adattatori residui e filtra le reads secondo i criteri predefiniti di qualità e lunghezza. `--detect_adapter_for_pe` abilita la rilevazione degli adattatori paired-end. Mantieni R1 e R2 appaiate: il comando non le unisce.

```bash
time fastp \
    --in1 "$R1" \
    --in2 "$R2" \
    --out1 results/trimmed/${SAMPLE}_R1.trimmed.fastq.gz \
    --out2 results/trimmed/${SAMPLE}_R2.trimmed.fastq.gz \
    --detect_adapter_for_pe \
    --thread "$THREADS" \
    --html results/qc/trimmed/${SAMPLE}.fastp.html \
    --json results/qc/trimmed/${SAMPLE}.fastp.json
```

**Risultato atteso:** Due FASTQ processati, un report HTML e uno JSON.

## Azione 2 — Confronta le statistiche delle reads

**Perché?** Misura l’effetto del processamento sul numero, sulla lunghezza e sulla qualità delle reads.

```bash
seqkit stats -a \
    "$R1" "$R2" \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
```

**Risultato atteso:** Confronta le quattro righe. Il test ha mantenuto 318.523 coppie di reads (come confermato dalle statistiche di allineamento).

## Azione 3 — Ripeti FastQC

**Perché?** Valuta nuovamente le reads processate usando lo stesso software di QC.

```bash
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/trimmed \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
ll results/qc/trimmed/
```

## Azione 4 — Integra i report con MultiQC

**Perché?** MultiQC raccoglie i report FastQC e fastp. `--dirs --dirs-depth 1` aggiunge il nome della directory ai campioni, evitando di confondere i report raw e trimmed; `--force` sostituisce un precedente report MultiQC.

```bash
time multiqc \
    results/qc/raw \
    results/qc/trimmed \
    --dirs \
    --dirs-depth 1 \
    --force \
    -o results/qc/multiqc
column -t -s $'\t' results/qc/multiqc/multiqc_data/multiqc_sources.txt
```

**Risultato atteso:** Quattro sorgenti FastQC e una fastp. Aggiorna il browser del modulo 04 e apri `multiqc/multiqc_report.html`.

## Note e interpretazione

Domande: quante reads sono state rimosse? La qualità o il contenuto di adattatori sono migliorati? Un trimming riuscito non implica necessariamente che fossero necessarie grandi modifiche.

---

[← Modulo precedente](../04_quality_control/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../06_read_alignment/README.it.md)
