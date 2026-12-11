# 08 — Statistiche di allineamento e copertura

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Statistiche di allineamento

Utilizziamo [SAMtools](https://www.htslib.org/) per valutare
la qualità degli allineamenti ottenuti nei moduli precedenti.
Il file di partenza è il BAM ordinato per coordinate,
con i duplicati marcati e il relativo indice.

```bash
# Check the final BAM and its index
ll results/alignment/${SAMPLE}.marked.bam*
```

Se la variabile `SAMPLE` non è definita, fare riferimento
al [modulo 02](../02_data_download/README.it.md).

Il comando `flagstat` esamina tutti i record del BAM
e li classifica in base ai bit del campo FLAG.

```bash
# Summarise alignment flags
samtools flagstat results/alignment/${SAMPLE}.marked.bam
```

<details>
<summary>Output completo — SAMtools flagstat (IRCA-F2-5026)</summary>

```text
637996 + 0 in total (QC-passed reads + QC-failed reads)
637046 + 0 primary
0 + 0 secondary
950 + 0 supplementary
29332 + 0 duplicates
29332 + 0 primary duplicates
623662 + 0 mapped (97.75% : N/A)
622712 + 0 primary mapped (97.75% : N/A)
637046 + 0 paired in sequencing
318523 + 0 read1
318523 + 0 read2
578170 + 0 properly paired (90.76% : N/A)
608590 + 0 with itself and mate mapped
14122 + 0 singletons (2.22% : N/A)
28972 + 0 with mate mapped to a different chr
19935 + 0 with mate mapped to a different chr (mapQ>=5)
```

</details>

### Interpretazione delle statistiche

| Categoria | Numero | Descrizione |
| --- | ---: | --- |
| in total | 637.996 | Tutti i record nel BAM |
| primary | 637.046 | Record primari, inclusi quelli non mappati |
| secondary | 0 | Allineamenti alternativi secondari |
| supplementary | 950 | Allineamenti supplementari di porzioni delle reads |
| duplicates | 29.332 | Record marcati come duplicati |
| primary duplicates | 29.332 | Record primari marcati come duplicati |
| mapped | 623.662 | Record allineati (97,75%) |
| primary mapped | 622.712 | Record primari allineati (97,75%) |
| paired in sequencing | 637.046 | Record appartenenti al sequenziamento paired-end |
| read1 | 318.523 | Record R1 della categoria paired |
| read2 | 318.523 | Record R2 della categoria paired |
| properly paired | 578.170 | Record allineati con flag di corretto appaiamento (90,76%) |
| with itself and mate mapped | 608.590 | Record per i quali entrambe le reads sono allineate |
| singletons | 14.122 | Reads allineate con mate non allineato |
| with mate mapped to a different chr | 28.972 | Record con mate su un'altra sequenza della reference |
| with mate mapped to a different chr (mapQ>=5) | 19.935 | Come sopra, con MAPQ del record ≥ 5 |

Ogni riga distingue i record QC-passed e QC-failed
in base al FLAG `0x200`, non in base ai risultati di FastQC.
In questo BAM tutti i record sono QC-passed secondo il FLAG.
`N/A` indica che la percentuale dei QC-failed non è definita,
poiché il relativo denominatore è zero.

I 637.046 record primari corrispondono alle 318.523 coppie
di reads conservate dopo fastp (modulo 05).
I 950 record supplementari spiegano perché il numero totale
di record BAM è superiore al numero di reads nei FASTQ.

```text
637046 + 950 = 637996
```

La percentuale di record primari allineati è:

```text
(622712 / 637046) × 100 = 97.75%
```

Il 90,76% di record properly paired indica che l'appaiamento
è compatibile con i criteri dell'allineatore. Non costituisce
una prova indipendente della correttezza degli allineamenti.

I 29.332 record duplicati corrispondono al 4,60% circa
dei record totali e sono ancora presenti nel BAM.

## 2. Statistiche per sequenza di riferimento

Il comando `idxstats` utilizza le informazioni dell'indice
BAM per riassumere gli allineamenti per sequenza di riferimento.

```bash
# Summarise alignments by reference sequence
samtools idxstats results/alignment/${SAMPLE}.marked.bam
```

L'output contiene quattro colonne, senza header:

| Colonna | Descrizione |
| --- | --- |
| 1 | Nome della sequenza di riferimento |
| 2 | Lunghezza della sequenza (bp) |
| 3 | Numero di record mappati |
| 4 | Numero di record non mappati |

<details>
<summary>Output completo — SAMtools idxstats (IRCA-F2-5026)</summary>

```text
chr1_region2    102000  14085   198
chr2_region1    102000  13176   100
chr3_region1    102000  12175   162
chr3_region2    102000  13543   171
chr4_region1    102000  14801   216
chr4_region2    102000  13618   154
chr5_region1    102000  98396   8189
chr5_region2    102000  20170   136
chr6_region1    102000  13702   135
chr6_region2    102000  12979   95
chr7_region2    102000  14436   172
chr8_region1    102000  13370   155
chr8_region2    102000  13316   124
chr9_region2    102000  13793   164
chr10_region1   102000  13699   141
chr10_region2   102000  12980   101
chr11_region1   102000  14180   156
chr11_region2   102000  22535   364
chr12_region1   102000  14285   162
chr13_region1   102000  13997   122
chr13_region2   102000  14784   169
chr14_region1   102000  12259   131
chr14_region2   102000  12990   111
chr16_region1   102000  12897   124
chr16_region2   102000  13278   157
chr17_region1   102000  12871   159
chr19_region1   102000  12219   118
chr19_region2   102000  13518   151
chr20_region1   102000  13817   150
chr22_region1   102000  13295   168
chr22_region2   102000  13750   201
chr24_region2   102000  13159   137
chr25_region1   102000  12205   206
chr25_region2   102000  12755   147
chr26_region1   102000  13739   138
chr26_region2   102000  12356   149
chr27_region1   102000  15470   178
chr28_region1   102000  13118   143
chr28_region2   102000  11946   168
*       0       0       212
```

</details>

L'output contiene 39 segmenti di 102.000 bp ciascuno,
più la riga finale `*`.

### Interpretazione delle statistiche

Per esempio, `chr1_region2` contiene 14.085 record mappati
e 198 record non mappati associati a questa sequenza.
Un record non mappato può avere RNAME e POS assegnati
in base alla posizione del mate mappato, come osservato
nel modulo 07. Non contribuisce per questo alla copertura.

La riga `*  0  0  212` indica 212 record non mappati
senza una sequenza di riferimento assegnata. Non rappresenta
un cromosoma o un segmento aggiuntivo.

Sommando le colonne 3 e 4 di tutte le righe dell'output,
inclusa `*`, otteniamo:

```text
Mapped:     623662
Unmapped:    14334
Total:      637996
```

Questi valori, calcolati dall'output di `idxstats`, coincidono
con i conteggi di `flagstat` (637.996 record totali meno
623.662 record mappati = 14.334 record non mappati).

`idxstats` conta i record, non le molecole indipendenti:
include anche duplicati e allineamenti supplementari, senza
applicare i filtri di qualità del successivo calcolo della copertura.

Nel nostro dataset, ogni sequenza rappresenta un segmento
estratto dal genoma originale. Un mate su una sequenza
diversa non implica necessariamente un cromosoma diverso.

Un primo risultato interessante è `chr5_region1`, con
98.396 record mappati e 8.189 non mappati associati.
La maggior parte degli altri segmenti, di identica lunghezza,
contiene circa 12.000–15.000 record mappati.
Nel paragrafo successivo verifichiamo se questa differenza
si riflette anche nella profondità di copertura.

## 3. Calcolo della copertura

La copertura descrive quanto e con quale profondità
le sequenze della reference sono rappresentate dalle reads.

- **Profondità (depth):** numero di basi delle reads allineate
  che coprono una determinata posizione. La profondità media
  include anche le posizioni con profondità zero.
- **Ampiezza (breadth):** percentuale di posizioni della reference
  coperte da almeno una base che supera i filtri applicati.

```bash
# Calculate coverage using mapping and base quality filters
samtools coverage -q 20 -Q 20 \
    results/alignment/${SAMPLE}.marked.bam \
    > results/alignment/${SAMPLE}.coverage.tsv

# Display the coverage table
column -t -s $'\t' results/alignment/${SAMPLE}.coverage.tsv
```

| Parametro | Descrizione |
| --- | --- |
| `-q 20` | Mapping quality minima: MAPQ ≥ 20 |
| `-Q 20` | Qualità minima delle basi: Phred ≥ 20 |
| `>` | Salva l'output in un file TSV |
| `column -t -s $'\t'` | Allinea le colonne del file tab-delimited |

Per impostazione predefinita, `samtools coverage` esclude
record non mappati, secondari, QC-failed e duplicati.
I record supplementari non sono esclusi automaticamente.
I filtri non modificano il BAM originale.

<details>
<summary>Output completo — SAMtools coverage (IRCA-F2-5026)</summary>

```text
#rname         startpos  endpos  numreads  covbases  coverage  meandepth  meanbaseq  meanmapq
chr1_region2   1         102000  13028     99901     97.9422   12.2888    36.8       58.8
chr2_region1   1         102000  12756     101916    99.9176   12.1487    37         59.9
chr3_region1   1         102000  11728     100511    98.5402   10.9675    36.4       59.9
chr3_region2   1         102000  12421     98542     96.6098   11.7161    36.8       58.3
chr4_region1   1         102000  13389     98595     96.6618   12.598     36.7       57.8
chr4_region2   1         102000  12289     98404     96.4745   11.7018    37.3       58.7
chr5_region1   1         102000  84272     94478     92.6255   79.8496    37.3       59.8
chr5_region2   1         102000  19203     100439    98.4696   18.3379    37.2       59.4
chr6_region1   1         102000  12769     98184     96.2588   12.1801    37.3       59
chr6_region2   1         102000  12310     98327     96.399    11.7378    37.2       59.5
chr7_region2   1         102000  13258     98893     96.9539   12.5932    37.2       58.9
chr8_region1   1         102000  12424     98107     96.1833   11.8018    37.2       58.9
chr8_region2   1         102000  12280     98826     96.8882   11.5805    36.8       59
chr9_region2   1         102000  12812     99077     97.1343   12.1422    37         58.9
chr10_region1  1         102000  12502     97712     95.7961   11.8696    37         58.8
chr10_region2  1         102000  12415     101548    99.5569   11.7528    36.9       59.7
chr11_region1  1         102000  13095     99509     97.5578   12.4856    37.2       58.8
chr11_region2  1         102000  20503     98850     96.9118   19.4329    37.2       57.5
chr12_region1  1         102000  13275     96761     94.8637   12.5715    36.9       58.6
chr13_region1  1         102000  13266     100201    98.2363   12.5957    37.1       59.3
chr13_region2  1         102000  13444     98597     96.6637   12.5887    36.7       57.2
chr14_region1  1         102000  11801     100659    98.6853   10.9945    36.2       59.8
chr14_region2  1         102000  12287     98139     96.2147   11.6456    37.1       59.5
chr16_region1  1         102000  12065     97646     95.7314   11.476     37.2       59.3
chr16_region2  1         102000  12438     99918     97.9588   11.7842    37         59.3
chr17_region1  1         102000  12134     95990     94.1078   11.4711    36.9       59.2
chr19_region1  1         102000  11709     101027    99.0461   10.9973    36.5       59.8
chr19_region2  1         102000  12666     96932     95.0314   12.0347    37.2       59.1
chr20_region1  1         102000  13032     100893    98.9147   12.3885    37.1       59.1
chr22_region1  1         102000  12191     97033     95.1304   11.3907    36.5       58.5
chr22_region2  1         102000  12700     99824     97.8667   12.1015    37.2       59.2
chr24_region2  1         102000  12432     100135    98.1716   11.6561    36.5       59.6
chr25_region1  1         102000  11510     100406    98.4373   10.6683    36.3       59.3
chr25_region2  1         102000  12194     101015    99.0343   11.4951    36.8       59.5
chr26_region1  1         102000  12999     100819    98.8422   12.3978    37.1       59.4
chr26_region2  1         102000  11660     98034     96.1118   10.9209    36.5       59.3
chr27_region1  1         102000  14300     99135     97.1912   13.4868    37         58
chr28_region1  1         102000  12211     97579     95.6657   11.6024    37.1       59
chr28_region2  1         102000  11471     98044     96.1216   10.6446    36.2       59.6
```

</details>

```bash
# Check the output file and the number of lines
ll results/alignment/${SAMPLE}.coverage.tsv
wc -l results/alignment/${SAMPLE}.coverage.tsv
```

Il file deve contenere 40 righe: 39 segmenti e un header.

### Interpretazione delle colonne

| Colonna | Descrizione |
| --- | --- |
| `#rname` | Nome della sequenza di riferimento |
| `startpos`, `endpos` | Coordinate iniziale e finale (1-based inclusive) |
| `numreads` | Numero di record allineati dopo i filtri sulle reads |
| `covbases` | Numero di posizioni coperte da almeno una base valida |
| `coverage` | Percentuale di posizioni coperte |
| `meandepth` | Profondità media, incluse le posizioni non coperte |
| `meanbaseq` | Qualità media delle basi considerate |
| `meanmapq` | Mapping quality media delle reads selezionate |

## 4. Interpretazione della copertura genomica

Consideriamo alcune regioni del nostro dataset:

| Regione | Basi coperte | Ampiezza (%) | Profondità media (×) |
| --- | ---: | ---: | ---: |
| `chr1_region2` | 99.901 | 97,94 | 12,29 |
| `chr2_region1` | 101.916 | 99,92 | 12,15 |
| `chr5_region1` | 94.478 | 92,63 | 79,85 |
| `chr5_region2` | 100.439 | 98,47 | 18,34 |
| `chr11_region2` | 98.850 | 96,91 | 19,43 |

Per `chr1_region2`, l'ampiezza si ottiene dividendo
il numero di basi coperte per la lunghezza della regione:

```text
(99901 / 102000) × 100 = 97.9422%
```

La profondità media è invece 12,2888×, cioè circa 12 basi
allineate per posizione, considerando anche le posizioni
prive di copertura.

### Confronto tra idxstats e coverage

| Regione | Record mappati (idxstats) | Record selezionati (coverage) |
| --- | ---: | ---: |
| `chr1_region2` | 14.085 | 13.028 |
| `chr2_region1` | 13.176 | 12.756 |
| `chr5_region1` | 98.396 | 84.272 |
| `chr5_region2` | 20.170 | 19.203 |
| `chr11_region2` | 22.535 | 20.503 |

Il numero di record in `numreads` è inferiore al numero
riportato da `idxstats` perché vengono applicati filtri
sugli allineamenti (MAPQ e FLAG). Il filtro sulle qualità
delle basi agisce invece sul contributo delle singole basi
alla copertura. La differenza tra i due conteggi non misura
quindi esclusivamente il numero di duplicati.

### Regioni con copertura anomala

La maggior parte dei segmenti presenta una profondità
media di circa 11–13× e un'ampiezza superiore al 95%.
`chr5_region1` presenta una profondità insolitamente elevata
(circa 80×), ma un'ampiezza inferiore a quella di molti altri
segmenti. Una profondità elevata non implica quindi che
l'intera regione sia coperta uniformemente.

L'elevata profondità potrebbe dipendere da sequenze ripetute,
variazioni del numero di copie o artefatti di allineamento,
anche dovuti all'utilizzo di una reference ridotta.
Queste statistiche non sono sufficienti per stabilirne la causa.
Una MAPQ media di 59,8 in `chr5_region1` non esclude
artefatti: la MAPQ dipende anche dalle sequenze alternative
presenti nella reference utilizzata. Non si può concludere
che la regione presenti una variazione del numero di copie.

La copertura è calcolata sui 39 segmenti completi di 102.000 bp,
incluso il padding di 1.000 bp a ciascuna estremità.
Nel prossimo modulo, il variant calling sarà limitato
agli intervalli core di 100.000 bp.

Documentazione SAMtools: [flagstat](https://www.htslib.org/doc/samtools-flagstat.html), [idxstats](https://www.htslib.org/doc/samtools-idxstats.html), [coverage](https://www.htslib.org/doc/samtools-coverage.html).

---

[← 07 — Processamento BAM](../07_bam_processing/README.it.md) | [Indice dei tutorial](../README.it.md) | [09 — Variant calling →](../09_variant_calling/README.it.md)
