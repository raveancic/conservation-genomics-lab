# 04 — Controllo di qualità con FastQC

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Valutare la qualità del sequenziamento prima del processamento delle reads.

**Software:** [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) · [Python](https://www.python.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Esegui FastQC

**Perché?** FastQC valuta qualità delle basi, contenuto GC, lunghezza delle sequenze, contenuto di adattatori e altre proprietà. Usa `--outdir`: la versione installata non accetta `-o`.

```bash
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/raw \
    "$R1" "$R2"
ll results/qc/raw/
```

**Risultato atteso:** Due report HTML e due archivi ZIP. Il test ha richiesto circa 9,5 secondi.

## Azione 2 — Apri i report nel browser

**Perché?** Apri un **secondo** terminale dalla radice del progetto e avvia un server HTTP locale. Lascialo attivo e torna al terminale originale per i comandi successivi.

```bash
python -m http.server 8000 \
    --bind 127.0.0.1 \
    --directory results/qc
```

**Risultato atteso:** Nella scheda **PORTS** di Codespaces apri la porta 8000 nel browser (icona del globo); mantieni la visibilità **Private**. Apri `raw/` e un file `_fastqc.html`. Se la porta non appare, usa Add Port / Forward a Port e inserisci 8000.

## Azione 3 — Interpreta il report

**Perché?** Osserva Per base sequence quality, Per sequence quality scores, Per sequence GC content, Sequence length distribution e Adapter content. Un avviso è un segnale diagnostico, non automaticamente un motivo per scartare i dati.

## Note e interpretazione

Domande: la qualità diminuisce alle estremità? Sono rilevabili adattatori? R1 e R2 differiscono? Queste reads ENA sembrano essere già state preprocessate, quindi ci aspettiamo un effetto modesto del trimming. Il server Python è stato collaudato in Codespaces; Live Preview integrato non è risultato affidabile nel test.

---

[← Modulo precedente](../03_fastq_exploration/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../05_read_trimming/README.it.md)
