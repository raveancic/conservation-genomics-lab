# 08 — Statistiche di allineamento e copertura

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Valutare allineamento, appaiamento, duplicati, profondità e ampiezza della copertura.

**Software:** [SAMtools](https://www.htslib.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Esamina le statistiche di allineamento

**Perché?** flagstat conta i record nelle diverse categorie di flag. Gli allineamenti primari rappresentano il record principale per read; quelli supplementari descrivono segmenti aggiuntivi. Il corretto appaiamento è definito dall’allineatore, non è una prova indipendente di allineamento corretto.

```bash
samtools flagstat results/alignment/${SAMPLE}.marked.bam
samtools idxstats results/alignment/${SAMPLE}.marked.bam
```

**Risultato atteso:** Test: 637.046 record primari, 97,75% di primari allineati, 90,76% properly paired, 29.332 duplicati primari (~4,60%). idxstats riporta i record allineati e non allineati per sequenza di riferimento.

## Azione 2 — Calcola la copertura

**Perché?** `samtools coverage` riporta il numero di basi coperte, la percentuale coperta e la profondità media per segmento della reference. `-q 20` imposta la qualità minima di allineamento e `-Q 20` quella delle basi; i duplicati sono esclusi per impostazione predefinita.

```bash
samtools coverage -q 20 -Q 20 \
    results/alignment/${SAMPLE}.marked.bam \
    > results/alignment/${SAMPLE}.coverage.tsv
column -t -s $'\t' results/alignment/${SAMPLE}.coverage.tsv
```

**Risultato atteso:** 39 righe (oltre all’header). La maggior parte dei segmenti nel test ha profondità media ~11–13× e ampiezza oltre il 95%; `chr5_region1` ha profondità insolitamente elevata (~80×).

## Note e interpretazione

La profondità è il numero medio di basi delle reads che coprono una posizione della reference, includendo nella media le posizioni a profondità zero. L’ampiezza è la frazione di posizioni coperte da almeno una base che supera i criteri. Profondità elevata può riflettere sequenze ripetute, numero di copie o artefatti di allineamento. Queste statistiche includono la reference con padding; il variant calling usa solo gli intervalli core. Un mate su un segmento diverso non implica necessariamente un cromosoma biologico differente.

---

[← Modulo precedente](../07_bam_processing/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../09_variant_calling/README.it.md)
