# 09 — Variant calling con BCFtools

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Inferire varianti e genotipi diploidi a partire dal BAM processato.

**Software:** [BCFtools](https://www.htslib.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Esplora gli intervalli target

**Perché?** Il file BED definisce gli intervalli core nelle coordinate locali della reference (inizio a partire da zero, fine esclusa). I 1.000 bp aggiuntivi per estremità aiutano l’allineamento ai margini dei core; non sono target del variant calling.

```bash
head data/metadata/goats/targets.core.lab.bed
wc -l data/metadata/goats/targets.core.lab.bed
```

**Risultato atteso:** 39 intervalli di 100.000 bp ciascuno (3,9 Mb in totale).

## Azione 2 — Esegui mpileup e call

**Perché?** mpileup combina le evidenze di allineamento e qualità delle basi per calcolare le verosimiglianze dei genotipi; call le usa per inferire varianti e genotipi. La pipe trasferisce BCF non compresso (`-Ou`) fra i programmi. La subshell usa pipefail per propagare errori di entrambi i programmi senza modificare il terminale interattivo principale.

```bash
time (
    set -o pipefail

    bcftools mpileup \
        -Ou \
        -f "$REF" \
        -R data/metadata/goats/targets.core.lab.bed \
        -q 20 \
        -Q 20 \
        -a FORMAT/DP,FORMAT/AD \
        results/alignment/${SAMPLE}.marked.bam \
    | bcftools call \
        -mv \
        -Oz \
        -o results/variants/${SAMPLE}.vcf.gz
)
```

**Risultato atteso:** Test: un campione, diploidia predefinita, tempo circa 11,6 secondi. L’output è un VCF compresso BGZF di varianti candidate.

## Note e interpretazione

Parametri: `-f` FASTA di riferimento; `-R` regioni target; `-q 20` MAPQ minima; `-Q 20` qualità minima delle basi; `-a FORMAT/DP,FORMAT/AD` profondità per campione e per allele; `-m` caller multiallelico; `-v` solo siti varianti; `-Oz` VCF compresso. I filtri predefiniti di mpileup escludono i duplicati marcati e limitano la profondità a 250 reads per file di input in una posizione. Non è stato applicato alcun filtraggio finale della qualità delle varianti o dei genotipi.

Un VCF contenente solo varianti non riporta tutti i siti omozigoti reference ad alta affidabilità. Non unire VCF individuali di sole varianti inferendo genotipi di popolazione trattando i record assenti come 0/0. Servirebbe un joint variant calling multisample.

---

[← Modulo precedente](../08_alignment_statistics/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../10_variant_exploration/README.it.md)
