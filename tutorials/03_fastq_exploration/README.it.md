
# 03 — Esplorazione dei file FASTQ

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Esplorazione del formato FASTQ

Il formato FASTQ contiene le sequenze nucleotidiche delle reads
e i punteggi di qualità associati a ciascuna base.

```bash
zcat "$R1" | head -n 8  # Display the first two R1 reads
zcat "$R2" | head -n 8  # Display the first two R2 reads
```

`zcat` decomprime il contenuto del file senza modificarlo,
mentre `head -n 8` visualizza soltanto le prime otto righe.
Il simbolo `|` (pipe) trasferisce l'output di un comando
all'input del comando successivo.

<details>
<summary>Output — Prime due reads R1</summary>

```text
@ERR340344.123 H3:C29CYACXX:7:1101:1935:2280/1
GTTTTCTTTTTTCCTTTCACCACTGGAGAAGTTCTCTGAACGTTTCCCTCTTATCCGAGCAGCCGGAAAGAAGTGAAAGCAATCAGACAGGTACTTTCTTG
+
CBCFFFFFHHHHHHHIGIGIIJJIJJJIIJIHIIIIJJIJJGIHHEHGCHEGIIIIJJJDGGIHHFDCD@C=C;@CDDDDD?ADDCCAB?B4:>C@C@:::
@ERR340344.3666 H3:C29CYACXX:7:1101:19717:2417/1
CAAGTTCGACGCCCACCGCTGGCTGGCCCGGGGCAAGGAGGACAACGAGCTG
+
@@@FFFADFHAHHGGHBGIIB?DFBHEFG>@G6=';;?@B@1(;A?BB?=?C
```

</details>

<details>
<summary>Output — Prime due reads R2</summary>

```text
@ERR340344.123 H3:C29CYACXX:7:1101:1935:2280/2
GTGAGGGCTTCCTCATGGATGAAATTATGGAACTGGATTAGATGCTCTCTAAATACCCTTACAGTTCTGAAATTTTGAGTTCAAATTTTCCCTCAAATGCA
+
@B@ADFFFHHHDH>EGGGHGIGHIGIBDGHEHIICHCBGGHEGGGIIHJGGEGIEHHGIIIGIGHJJACGI>CDGIHEHCEHEB@DCDB>@CCEB>@5;>>
@ERR340344.3666 H3:C29CYACXX:7:1101:19717:2417/2
TCCTCCCAAGAGTCCCAGGGCAAGGGCAACGCCAGCCCCAGCAAAGAGTGGTCCACGGTGGCATTTCAGCACAGCCCAGGTCAGGAGAGTCAC
+
@@BFDDDDHFFH:C4:CC??FF;HEGBDFB8@FIG;FEGEG;@@;FC@=@1.7?ECCE(;>666@>>C3@ABDC<<(9<<@@:A94<80+:AC
```

</details>

Ogni record FASTQ è organizzato in quattro righe:

| Riga | Contenuto |
| --- | --- |
| 1 | Identificativo della read, preceduto da `@` |
| 2 | Sequenza nucleotidica |
| 3 | Separatore `+` |
| 4 | Punteggi di qualità delle singole basi |

Confrontando gli identificativi nei due file, si osserva
che le reads R1 e R2 appartenenti allo stesso frammento
condividono lo stesso identificativo e sono distinte
dai suffissi `/1` e `/2`.

## 2. Qualità delle basi: Phred score

Il Phred score (Q) esprime la probabilità stimata
che una base sia stata identificata erroneamente
durante il sequenziamento.

$$
Q = -10 \log_{10}(P_{errore})
$$

| Phred score | Probabilità di errore | Accuratezza stimata | Carattere Phred+33 |
| --- | --- | --- | --- |
| Q10 | 10% | 90% | `+` |
| Q20 | 1% | 99% | `5` |
| Q30 | 0,1% | 99,9% | `?` |
| Q40 | 0,01% | 99,99% | `I` |

Nel formato FASTQ con codifica Phred+33,
ogni punteggio di qualità è rappresentato
da un singolo carattere ASCII.

La sequenza nucleotidica e la stringa delle qualità
devono quindi avere la stessa lunghezza.

## 3. Conteggio delle reads

```bash
zcat "$R1" | wc -l                   # Count the number of lines
zcat "$R1" | awk 'END {print NR/4}'  # Calculate the number of reads
```

```text
1274208
318552
```

`wc -l` conta il numero di righe, mentre `awk` divide
il numero totale di righe (`NR`) per quattro.

Il file R1 contiene **318.552 reads**.

Poiché i dati sono paired-end, ci aspettiamo lo stesso
numero di reads nel file R2.

## 4. Statistiche dei dati di sequenziamento

[SeqKit](https://bioinf.shenwei.me/seqkit/) permette
di esplorare e manipolare file FASTA e FASTQ.

```bash
seqkit stats -a "$R1" "$R2"  # Calculate detailed FASTQ statistics
```

<details>
<summary>Output completo — SeqKit</summary>

```text
file                                 format  type  num_seqs     sum_len  min_len  avg_len  max_len   Q1   Q2   Q3  sum_gap  N50  N50_num  Q20(%)  Q30(%)  AvgQual  GC(%)    sum_n
data/fastq/IRCA-F2-5026_R1.fastq.gz  FASTQ   DNA    318,552  31,715,527       30     99.6      101  101  101  101        0  101  157,008   97.84    92.6    23.52  40.51  152,402
data/fastq/IRCA-F2-5026_R2.fastq.gz  FASTQ   DNA    318,552  31,415,721       30     98.6      101  101  101  101        0  101  155,524    98.2   92.62    27.39  40.71      127
```

</details>

### Principali statistiche

| Parametro | R1 | R2 |
| --- | ---: | ---: |
| Numero di reads (`num_seqs`) | 318.552 | 318.552 |
| Numero totale di basi (`sum_len`) | 31.715.527 | 31.415.721 |
| Lunghezza minima (`min_len`) | 30 bp | 30 bp |
| Lunghezza media (`avg_len`) | 99,6 bp | 98,6 bp |
| Lunghezza massima (`max_len`) | 101 bp | 101 bp |
| Basi con qualità ≥ Q20 | 97,84% | 98,20% |
| Basi con qualità ≥ Q30 | 92,60% | 92,62% |
| Contenuto GC (`GC%`) | 40,51% | 40,71% |
| Numero di basi N (`sum_n`) | 152.402 | 127 |

Entrambi i file contengono lo stesso numero di reads,
con lunghezze medie prossime a 100 bp.

Oltre il 92% delle basi presenta una qualità pari
o superiore a Q30.

Si osserva tuttavia una differenza nel numero di basi
indeterminate (`N`) tra R1 e R2, che approfondiremo
durante il controllo di qualità.

## 5. Organizzazione delle directory dei risultati

Manteniamo separati i dati di sequenziamento originali
dai risultati generati durante le analisi.

```bash
# Create output directories for each analysis step
mkdir -p results/qc/raw \
         results/qc/trimmed \
         results/trimmed \
         results/alignment \
         results/variants

tree -L 3 results/  # Inspect the output directory structure
```

```text
results/
├── alignment
├── qc
│   ├── raw
│   └── trimmed
├── trimmed
└── variants
```

Il parametro `-p` permette di creare anche le directory
superiori mancanti e di rieseguire il comando
senza errori se le directory esistono già.

| Directory | Contenuto |
| --- | --- |
| `results/qc/raw/` | Report di qualità delle reads originali |
| `results/qc/trimmed/` | Report di qualità delle reads processate |
| `results/trimmed/` | File FASTQ dopo il trimming |
| `results/alignment/` | Allineamenti SAM e BAM |
| `results/variants/` | Varianti genomiche in formato VCF |

<details>
<summary>Struttura del progetto al termine delle analisi</summary>

```text
results/
├── alignment
│   ├── IRCA-F2-5026.bam
│   ├── IRCA-F2-5026.coverage.tsv
│   ├── IRCA-F2-5026.fixmate.bam
│   ├── IRCA-F2-5026.marked.bam
│   ├── IRCA-F2-5026.marked.bam.bai
│   ├── IRCA-F2-5026.namesort.bam
│   ├── IRCA-F2-5026.sam
│   └── IRCA-F2-5026.sorted.bam
├── qc
│   ├── multiqc
│   │   ├── multiqc_data
│   │   └── multiqc_report.html
│   ├── raw
│   │   ├── IRCA-F2-5026_R1_fastqc.html
│   │   ├── IRCA-F2-5026_R1_fastqc.zip
│   │   ├── IRCA-F2-5026_R2_fastqc.html
│   │   └── IRCA-F2-5026_R2_fastqc.zip
│   └── trimmed
│       ├── IRCA-F2-5026.fastp.html
│       ├── IRCA-F2-5026.fastp.json
│       ├── IRCA-F2-5026_R1.trimmed_fastqc.html
│       ├── IRCA-F2-5026_R1.trimmed_fastqc.zip
│       ├── IRCA-F2-5026_R2.trimmed_fastqc.html
│       └── IRCA-F2-5026_R2.trimmed_fastqc.zip
├── trimmed
│   ├── IRCA-F2-5026_R1.trimmed.fastq.gz
│   └── IRCA-F2-5026_R2.trimmed.fastq.gz
└── variants
    ├── IRCA-F2-5026.stats.txt
    ├── IRCA-F2-5026.vcf.gz
    └── IRCA-F2-5026.vcf.gz.tbi

9 directories, 24 files
```

Questi file verranno generati progressivamente
durante i moduli successivi del laboratorio.

</details>

---

[← 02 — Download dei dati](../02_data_download/README.it.md) | [Indice dei tutorial](../README.it.md) | [04 — Controllo di qualità →](../04_quality_control/README.it.md)
