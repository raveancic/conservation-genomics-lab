# 07 — Processamento BAM: ordinamento, mate e duplicati

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Preparare un BAM ordinato per coordinate, con duplicati marcati e indice per le analisi successive.

**Software:** [SAMtools](https://www.htslib.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Ordina per nome della read

**Perché?** Raggruppa i record con lo stesso query name, in modo da esaminare insieme R1 e R2 dello stesso frammento. `-n` seleziona l’ordinamento naturale per nome.

```bash
time samtools sort -n \
    -o results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.bam
```

## Azione 2 — Aggiorna le informazioni sui mate

**Perché?** `fixmate` aggiorna coordinate del mate, lunghezza del frammento e flag relativi al mate, e fornisce informazioni sul CIGAR del mate. `-m` aggiunge i punteggi del mate (`ms`) usati da markdup. Non riallinea le reads e non corregge le sequenze nucleotidiche.

```bash
time samtools fixmate -m \
    results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.fixmate.bam
```

## Azione 3 — Ordina per coordinate genomiche

**Perché?** L’ordinamento per coordinate raggruppa gli allineamenti per sequenza di riferimento e posizione, non per nome della read. È necessario per markdup e per l’indicizzazione.

```bash
time samtools sort \
    -o results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.fixmate.bam
```

## Azione 4 — Marca i potenziali duplicati

**Perché?** Reads con coordinate delle estremità e orientamento coincidenti possono derivare da copie della stessa molecola originale. markdup usa le informazioni di allineamento e del mate e i punteggi di qualità delle basi per scegliere un rappresentante. `-s` stampa le statistiche; senza `-r`, i duplicati rimangono nel BAM con flag 0x400.

```bash
time samtools markdup -s \
    results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.marked.bam
```

**Risultato atteso:** Test: 29.332 record di allineamento primario marcati come duplicati; si contano i record, non le coppie.

## Azione 5 — Indicizza e verifica il BAM finale

**Perché?** Il BAI permette l’accesso diretto agli intervalli genomici. quickcheck verifica l’header e il marcatore di fine file; non è una validazione esaustiva di ogni record.

```bash
samtools index results/alignment/${SAMPLE}.marked.bam
samtools quickcheck -v results/alignment/${SAMPLE}.marked.bam
ll results/alignment/
```

**Risultato atteso:** Un `.marked.bam` e `.marked.bam.bai`; quickcheck non stampa nulla se il controllo di base è superato.

## Note e interpretazione

Domanda: perché serve l’ordinamento per nome prima di fixmate ma quello per coordinate prima di markdup? Conserva i file intermedi per l’esercitazione. La marcatura dei duplicati è un criterio euristico, non prova di duplicazione PCR; i nomi delle reads depositate non conservano le coordinate ottiche.

---

[← Modulo precedente](../06_read_alignment/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../08_alignment_statistics/README.it.md)
