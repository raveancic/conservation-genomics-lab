---
noteId: "61f70110f55c11f19ebb4399050ad0a8"
tags: []

---

# 09 — Variant calling con BCFtools

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

Dopo il processamento del BAM e la valutazione della copertura,
utilizziamo [BCFtools](https://www.htslib.org/) per identificare
le differenze tra il genoma dell'individuo e la reference e inferire
i genotipi diploidi a partire dalle evidenze di sequenziamento.

## 1. Esplorazione degli intervalli target

La reference del laboratorio comprende 39 segmenti di 102.000 bp:
100.000 bp di sequenza target (core) e 1.000 bp aggiuntivi (padding)
per ciascuna estremità. Il padding riduce gli effetti di margine
nell'allineamento; il variant calling è ristretto agli intervalli core.

```bash
# Inspect the target intervals
head data/metadata/goats/targets.core.lab.bed

# Count target intervals
wc -l data/metadata/goats/targets.core.lab.bed
```

<details>
<summary>Output — Primi dieci intervalli e numero totale di intervalli</summary>

```text
chr1_region2    1000    101000
chr2_region1    1000    101000
chr3_region1    1000    101000
chr3_region2    1000    101000
chr4_region1    1000    101000
chr4_region2    1000    101000
chr5_region1    1000    101000
chr5_region2    1000    101000
chr6_region1    1000    101000
chr6_region2    1000    101000
39 data/metadata/goats/targets.core.lab.bed
```

</details>

Il file BED contiene tre colonne:

| Campo | Descrizione |
| --- | --- |
| 1 — Chromosome | Nome del segmento della reference |
| 2 — Start | Coordinata iniziale, 0-based e inclusa |
| 3 — End | Coordinata finale, esclusa |

L'intervallo BED `1000–101000` corrisponde alle posizioni
`1001–101000` in coordinate 1-based inclusive, utilizzate nel VCF.

```text
Reference:  1       1001                    101000      102000
            |--------|-------------------------|----------|
             padding          core               padding
              1 kb           100 kb                1 kb
```

La lunghezza complessiva dei target è:

```text
39 × (101000 - 1000) = 3,900,000 bp
```

Le coordinate sono locali alla reference ridotta, non quelle
originali dei cromosomi del genoma di capra. La restrizione delle
regioni non garantisce che l'intera estensione di un indel resti
all'interno del core.

## 2. Dal BAM al genotipo

### BCFtools mpileup

Per ogni posizione, `mpileup` raccoglie le evidenze delle reads
allineate, considerando il CIGAR e la qualità delle basi e degli
allineamenti. Stima le verosimiglianze dei possibili genotipi
(*genotype likelihoods*, P(dati | genotipo)).

### BCFtools call

`call` utilizza le verosimiglianze e un modello statistico per
inferire gli alleli presenti e il genotipo del campione.

Consideriamo un esempio schematico di SNP biallelico, non un
risultato del nostro dataset, assumendo osservazioni di alta qualità:

```text
Reference: A
Reads:     A A A A A A G G G G G G

REF = A
ALT = G
DP  = 12
AD  = 6,6
```

| Genotipo | Interpretazione | Evidenza attesa |
| --- | --- | --- |
| `0/0` (A/A) | Omozigote reference | Prevalentemente A |
| `0/1` (A/G) | Eterozigote | Sia A sia G |
| `1/1` (G/G) | Omozigote alternativo | Prevalentemente G |

In questo esempio il genotipo eterozigote è plausibile. Il caller
non applica semplicemente una soglia del 50%: considera anche la
qualità delle osservazioni, la probabilità di errore e il modello
statistico. La verosimiglianza non è la probabilità a posteriori
che il genotipo sia corretto.

Le verosimiglianze possono essere rappresentate nel campo `PL`
(Phred-scaled likelihoods), con il valore più basso associato
al genotipo con verosimiglianza maggiore. Il campo `GT` rappresenta
il genotipo inferito. Il simbolo `/` indica che non è stato
assegnato il phase.

## 3. Variant calling

Utilizziamo il BAM finale indicizzato del modulo 07, la stessa
reference utilizzata per l'allineamento e il BED degli intervalli core.

```bash
# Compute genotype likelihoods and call variants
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

### Parametri di mpileup

| Parametro | Descrizione |
| --- | --- |
| `-Ou` | BCF binario non compresso, trasferito alla pipe |
| `-f "$REF"` | Reference FASTA indicizzata |
| `-R` | File BED delle regioni target |
| `-q 20` | MAPQ minima delle reads |
| `-Q 20` | Qualità minima delle basi |
| `-a FORMAT/DP,FORMAT/AD` | Aggiunge profondità per campione e per allele |

### Parametri di call

| Parametro | Descrizione |
| --- | --- |
| `-m` | Modello di variant calling multiallelico |
| `-v` | Riporta soltanto i siti chiamati varianti |
| `-Oz` | VCF compresso in formato BGZF |
| `-o` | File di output |

La pipe (`|`) trasferisce il BCF da `mpileup` a `call` senza
scrivere un file intermedio. `set -o pipefail` consente di
rilevare un errore in uno qualsiasi dei due programmi; le
parentesi confinano questa impostazione a una subshell.

<details>
<summary>Output — Variant calling di IRCA-F2-5026</summary>

```text
Note: none of --samples-file, --ploidy or --ploidy-file given, assuming all sites are diploid
[mpileup] 1 samples in 1 input files
[mpileup] maximum number of reads per input file set to -d 250

real    0m12.243s
user    0m12.962s
sys     0m0.308s
```

</details>

| Messaggio | Interpretazione |
| --- | --- |
| `assuming all sites are diploid` | Non abbiamo specificato la ploidia; vengono assunti due alleli per sito, appropriato per questi intervalli autosomici |
| `1 samples in 1 input files` | Un campione identificato in un BAM |
| `-d 250` | Limite predefinito di profondità per posizione e per file di input |
| `real 0m12.243s` | Tempo trascorso durante il collaudo |

Il limite di 250 riguarda le singole posizioni, non la profondità
media di un segmento. Non è stato modificato in questo esercizio.

### Filtri e profondità

`mpileup` esclude per default i record non mappati, secondari,
QC-failed e marcati come duplicati. Applica inoltre le proprie
regole di gestione delle coppie, delle sovrapposizioni tra mate
e della qualità delle basi in prossimità di allineamenti incerti
(BAQ). Per questo la profondità nel VCF può differire da quella
calcolata nel modulo 08, anche con le stesse soglie Q20.

`FORMAT/DP` descrive la profondità delle osservazioni di qualità
sufficiente per il campione, mentre `FORMAT/AD` riporta il supporto
per gli alleli nell'ordine REF, ALT1, ALT2, ecc. La loro somma non
è necessariamente identica a DP.

## 4. File VCF generato

```bash
# Check the generated VCF file
ll results/variants/${SAMPLE}.vcf.gz
```

Il file prodotto è `IRCA-F2-5026.vcf.gz`, contenente varianti
candidate, comprese sostituzioni nucleotidiche e piccoli indel.
Non abbiamo ancora applicato un filtraggio finale delle varianti
o dei genotipi, ad esempio in base a QUAL, DP o qualità del genotipo.

Con `-v`, un sito assente dal VCF non equivale necessariamente
a un genotipo `0/0`: potrebbe essere monomorfico rispetto alla
reference, non sufficientemente coperto o non chiamato come variante.

Per le analisi di popolazione, non bisogna trattare le assenze
nei VCF individuali di sole varianti come omozigoti reference.
Una strategia appropriata è il joint variant calling dei BAM
multisample, mantenendo distinti i genotipi mancanti dai genotipi `0/0`.

Nel modulo 10 indicizzeremo ed esploreremo il VCF e le sue statistiche.

Per ulteriori informazioni: [BCFtools manual](https://samtools.github.io/bcftools/bcftools.html).

---

[← 08 — Statistiche di allineamento e copertura](../08_alignment_statistics/README.it.md) | [Indice dei tutorial](../README.it.md) | [10 — Esplorazione delle varianti →](../10_variant_exploration/README.it.md)
