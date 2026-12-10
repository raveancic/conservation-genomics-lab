# 06 — Allineamento delle reads con BWA

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Allineare le reads paired-end alla reference ed esplorare i formati SAM/BAM.

**Software:** [BWA](https://github.com/lh3/bwa) · [SAMtools](https://www.htslib.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Indicizza la reference

**Perché?** BWA crea un indice per la ricerca efficiente delle sequenze; l’indice FASTA consente l’accesso diretto agli intervalli della reference. Sono due tipi di indice differenti.

```bash
time bwa index "$REF"
samtools faidx "$REF"
ll data/reference/
```

**Risultato atteso:** FASTA, FAI e file di indice BWA (`.amb`, `.ann`, `.bwt`, `.pac`, `.sa`).

## Azione 2 — Allinea le reads paired-end

**Perché?** BWA MEM usa la similarità di sequenza e l’informazione paired-end per inferire gli allineamenti più plausibili. `-t` indica i thread; `-R` definisce il read group (ID, campione SM e piattaforma PL); `>` redirige il SAM in un file. BWA richiede le sequenze letterali backslash-t nell’argomento read group.

```bash
time bwa mem \
    -t "$THREADS" \
    -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
    "$REF" \
    results/trimmed/${SAMPLE}_R1.trimmed.fastq.gz \
    results/trimmed/${SAMPLE}_R2.trimmed.fastq.gz \
    > results/alignment/${SAMPLE}.sam
```

**Risultato atteso:** Nel test, l’allineamento ha richiesto circa 37 secondi. BWA ha stimato una lunghezza media del frammento in orientamento FR di circa 348 bp, maggiore della somma delle lunghezze nominali delle reads (~200 bp).

## Azione 3 — Esplora il file SAM

**Perché?** L’header descrive la reference e il campione; i record di allineamento contengono nomi delle reads, flag, nomi delle sequenze di riferimento, posizioni (a partire da 1), MAPQ, CIGAR, informazioni sul mate, sequenza e qualità delle basi.

```bash
samtools view -H results/alignment/${SAMPLE}.sam
samtools view -H results/alignment/${SAMPLE}.sam | grep '^@RG'
samtools view results/alignment/${SAMPLE}.sam | head -n 5
```

**Risultato atteso:** Il read group deve includere `ID:IRCA-F2-5026`, `SM:IRCA-F2-5026` e `PL:ILLUMINA`.

## Azione 4 — Converti SAM in BAM

**Perché?** BAM codifica i record di allineamento in un formato binario compresso. Conserva le informazioni di allineamento riducendo lo spazio occupato.

```bash
time samtools view -b \
    -o results/alignment/${SAMPLE}.bam \
    results/alignment/${SAMPLE}.sam
ll results/alignment/
```

**Risultato atteso:** Test: SAM ~205 MiB, BAM ~67 MiB.

## Note e interpretazione

MAPQ stima l’affidabilità della posizione di allineamento; la qualità della base stima l’affidabilità dell’identificazione del nucleotide. La reference è ridotta, quindi posizioni di allineamento alternative esterne ai segmenti non sono disponibili. L’affidabilità dell’allineamento è condizionata dalla reference usata.

---

[← Modulo precedente](../05_read_trimming/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../07_bam_processing/README.it.md)
