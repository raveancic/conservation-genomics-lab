
# 05 — Trimming e confronto della qualità

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Trimming e filtraggio delle reads con fastp

[fastp](https://github.com/OpenGene/fastp) permette di rimuovere
eventuali adattatori residui e filtrare le reads in base
alla qualità delle basi e alla lunghezza delle sequenze.

Verificare le variabili definite nel modulo 02:

```bash
echo "$SAMPLE"    # Sample identifier
echo "$THREADS"   # Number of threads
ls -lh "$R1" "$R2"  # Check the input FASTQ files
```

Se le variabili sono vuote, ridefinirle seguendo
il [modulo 02](../02_data_download/README.it.md) prima di continuare.

```bash
# Trim adapters and filter paired-end reads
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

| Parametro | Descrizione |
| --- | --- |
| `--in1`, `--in2` | File FASTQ originali |
| `--out1`, `--out2` | File FASTQ processati |
| `--detect_adapter_for_pe` | Rilevazione automatica delle sequenze degli adattatori paired-end |
| `--thread` | Numero di thread |
| `--html` | Report HTML |
| `--json` | Report JSON utilizzabile da MultiQC |

Le reads R1 e R2 vengono mantenute appaiate.
Il comando non effettua il merging delle reads.

<details>
<summary>Output — Report di fastp</summary>

```text
Detecting adapter sequence for read1...
No adapter detected for read1

Detecting adapter sequence for read2...
No adapter detected for read2

Read1 before filtering:
total reads: 318552
total bases: 31715527
Q20 bases: 31031952(97.8447%)
Q30 bases: 29367035(92.5951%)
Q40 bases: 10873655(34.285%)

Read2 before filtering:
total reads: 318552
total bases: 31415721
Q20 bases: 30850888(98.2021%)
Q30 bases: 29097747(92.6216%)
Q40 bases: 10712528(34.0993%)

Read1 after filtering:
total reads: 318523
total bases: 31712019
Q20 bases: 31028752(97.8454%)
Q30 bases: 29364478(92.5973%)
Q40 bases: 10873330(34.2877%)

Read2 after filtering:
total reads: 318523
total bases: 31413214
Q20 bases: 30849177(98.2045%)
Q30 bases: 29096399(92.6247%)
Q40 bases: 10712351(34.1014%)

Filtering result:
reads passed filter: 637046
reads failed due to low quality: 58
reads failed due to too many N: 0
reads failed due to too short: 0
reads failed due to adapter dimer: 0
reads with adapter trimmed: 72
bases trimmed due to adapters: 2309

Duplication rate: 0.415631%

Insert size peak (evaluated by paired-end reads): 171

JSON report: results/qc/trimmed/IRCA-F2-5026.fastp.json
HTML report: results/qc/trimmed/IRCA-F2-5026.fastp.html

fastp v1.4.0, time used: 22 seconds

real    0m22.861s
user    0m23.349s
sys     0m0.955s
```

</details>

### Risultati del processamento

| Parametro | Valore |
| --- | ---: |
| Coppie di reads iniziali | 318.552 |
| Coppie di reads conservate | 318.523 |
| Reads eliminate | 58 |
| Reads sottoposte ad adapter trimming | 72 |
| Basi rimosse perché associate ad adattatori | 2.309 |
| Percentuale di reads conservate | 99,9909% |

Sebbene fastp non abbia identificato automaticamente
una sequenza consenso degli adattatori, ha comunque
rimosso adattatori residui attraverso l'analisi
della sovrapposizione delle reads paired-end.

Sono state eliminate soltanto 29 coppie di reads
a causa del filtro di qualità.


## 2. Confronto delle statistiche prima e dopo il trimming

Utilizzare [SeqKit](https://bioinf.shenwei.me/seqkit/)
per confrontare direttamente i file FASTQ originali
e quelli processati.

```bash
# Compare original and processed FASTQ files
seqkit stats -a \
    "$R1" "$R2" \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz
```

Il simbolo `*` (wildcard) permette di selezionare
entrambi i file FASTQ processati con un'unica espressione.
Il parametro `-a` restituisce statistiche aggiuntive.

<details>
<summary>Output completo — SeqKit</summary>

```text
file                                              format  type  num_seqs     sum_len  min_len  avg_len  max_len   Q1   Q2   Q3  sum_gap  N50  N50_num  Q20(%)  Q30(%)  AvgQual  GC(%)    sum_n
data/fastq/IRCA-F2-5026_R1.fastq.gz               FASTQ   DNA    318,552  31,715,527       30     99.6      101  101  101  101        0  101  157,008   97.84    92.6    23.52  40.51  152,402
data/fastq/IRCA-F2-5026_R2.fastq.gz               FASTQ   DNA    318,552  31,415,721       30     98.6      101  101  101  101        0  101  155,524    98.2   92.62    27.39  40.71      127
results/trimmed/IRCA-F2-5026_R1.trimmed.fastq.gz  FASTQ   DNA    318,523  31,712,019       30     99.6      101  101  101  101        0  101  156,991   97.85    92.6    23.52  40.51  152,393
results/trimmed/IRCA-F2-5026_R2.trimmed.fastq.gz  FASTQ   DNA    318,523  31,413,214       30     98.6      101  101  101  101        0  101  155,511    98.2   92.62     27.4  40.71      127
```

</details>

### Principali statistiche

| Parametro | R1 raw | R1 trimmed | R2 raw | R2 trimmed |
| --- | ---: | ---: | ---: | ---: |
| Numero di reads | 318.552 | 318.523 | 318.552 | 318.523 |
| Numero totale di basi | 31.715.527 | 31.712.019 | 31.415.721 | 31.413.214 |
| Lunghezza media (bp) | 99,6 | 99,6 | 98,6 | 98,6 |
| Q20 (%) | 97,84 | 97,85 | 98,20 | 98,20 |
| Q30 (%) | 92,60 | 92,60 | 92,62 | 92,62 |
| GC (%) | 40,51 | 40,51 | 40,71 | 40,71 |
| Numero di N | 152.402 | 152.393 | 127 | 127 |

Le statistiche confermano i risultati di fastp:

- Sono state eliminate soltanto 29 coppie di reads.
- La lunghezza media e la qualità delle basi rimangono
  sostanzialmente invariate.
- Il numero di basi indeterminate in R1 diminuisce
  di sole 9 unità.

Il modesto effetto del trattamento è coerente con
l'ipotesi che i dati siano già stati sottoposti
a preprocessing prima della deposizione in ENA.

SeqKit fornisce una verifica indipendente dei risultati,
calcolando le statistiche direttamente dai file FASTQ
senza utilizzare i report generati da fastp.


## 3. Visualizzazione del report di fastp

Verificare i file generati:

```bash
ll results/trimmed/     # Inspect processed FASTQ files
ll results/qc/trimmed/  # Inspect quality reports
```

Utilizzando il server HTTP Python avviato nel modulo 04,
accedere alla directory `trimmed/`, corrispondente
a `results/qc/trimmed/` nel filesystem del progetto,
e aprire `IRCA-F2-5026.fastp.html`.

Il report permette di confrontare direttamente
le caratteristiche delle reads prima e dopo il processamento.

## 4. Controllo di qualità dopo il trimming

Ripetiamo l'analisi con FastQC per valutare
le reads processate utilizzando gli stessi parametri
del controllo di qualità iniziale.

```bash
# Run FastQC on processed paired-end reads
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/trimmed \
    results/trimmed/${SAMPLE}_R*.trimmed.fastq.gz

ll results/qc/trimmed/  # Inspect the generated reports
```

<details>
<summary>Output — FastQC post-trimming (estratto)</summary>

```text
Started analysis of IRCA-F2-5026_R1.trimmed.fastq.gz
Approx 5% complete for IRCA-F2-5026_R1.trimmed.fastq.gz
...
Approx 95% complete for IRCA-F2-5026_R1.trimmed.fastq.gz

Started analysis of IRCA-F2-5026_R2.trimmed.fastq.gz
Approx 5% complete for IRCA-F2-5026_R2.trimmed.fastq.gz
...
Approx 95% complete for IRCA-F2-5026_R2.trimmed.fastq.gz

real    0m9.614s
user    0m10.935s
sys     0m0.481s
```

</details>

I nuovi report FastQC sono:

```text
IRCA-F2-5026_R1.trimmed_fastqc.html
IRCA-F2-5026_R1.trimmed_fastqc.zip
IRCA-F2-5026_R2.trimmed_fastqc.html
IRCA-F2-5026_R2.trimmed_fastqc.zip
```

## 5. Integrazione dei report con MultiQC

[MultiQC](https://multiqc.info/) raccoglie i risultati
prodotti da diversi software bioinformatici
e li integra in un unico report interattivo.

Utilizziamo MultiQC per confrontare i report FastQC
delle reads originali e processate,
insieme alle statistiche di fastp.

```bash
# Aggregate raw and trimmed quality reports
time multiqc \
    results/qc/raw \
    results/qc/trimmed \
    --dirs \
    --dirs-depth 1 \
    --force \
    -o results/qc/multiqc
```

| Parametro | Descrizione |
| --- | --- |
| `results/qc/raw` | Report delle reads originali |
| `results/qc/trimmed` | Report delle reads processate |
| `--dirs` | Aggiunge il nome della directory al nome del campione |
| `--dirs-depth 1` | Utilizza l'ultimo livello della directory |
| `--force` | Sovrascrive un eventuale report precedente |
| `-o` | Directory di output |

<details>
<summary>Output — MultiQC</summary>

```text
/// MultiQC v1.35

     update_config | Prepending directory to sample names
       file_search | Search path: /workspaces/conservation-genomics-lab/results/qc/raw
       file_search | Search path: /workspaces/conservation-genomics-lab/results/qc/trimmed
             fastp | Found 1 reports
            fastqc | Found 4 reports
     write_results | Data        : results/qc/multiqc/multiqc_data   (overwritten)
     write_results | Report      : results/qc/multiqc/multiqc_report.html   (overwritten)
           multiqc | MultiQC complete

real    0m16.697s
user    0m1.751s
sys     0m0.281s
```

</details>

Verificare quali report sono stati integrati:

```bash
# Inspect the reports included in MultiQC
column -t -s $'\t' \
    results/qc/multiqc/multiqc_data/multiqc_sources.txt
```

MultiQC deve aver identificato cinque sorgenti:

- FastQC — R1 raw
- FastQC — R2 raw
- FastQC — R1 trimmed
- FastQC — R2 trimmed
- fastp — report di processamento paired-end

## 6. Interpretazione del report MultiQC

Utilizzare il server Python già attivo nel secondo terminale.

Nel browser, aprire la directory `multiqc/`
e selezionare `multiqc_report.html`.

Confrontare le reads prima e dopo il processamento:

| Parametro | Informazione |
| --- | --- |
| Per base sequence quality | Variazione della qualità lungo le reads |
| Per base N content | Presenza di basi indeterminate |
| Sequence length distribution | Effetto del trimming sulla lunghezza |
| Adapter content | Presenza di adattatori residui |
| General Statistics | Confronto delle statistiche complessive |

Prestare particolare attenzione alle anomalie osservate
nel modulo 04:

- Bassa qualità nelle prime posizioni di R1.
- Elevata frequenza di N nella seconda posizione di R1.
- Variabilità nella lunghezza delle reads.

Il comando fastp utilizzato non prevede la rimozione
sistematica delle prime basi né il trimming delle regioni
a bassa qualità mediante sliding window.
Alcune anomalie possono quindi rimanere anche dopo il trattamento.

Un preprocessing efficace non implica necessariamente
grandi cambiamenti nei dati o la scomparsa di tutti
i warning e failure di FastQC.

---

[← 04 — Controllo di qualità](../04_quality_control/README.it.md) | [Indice dei tutorial](../README.it.md) | [06 — Allineamento delle reads →](../06_read_alignment/README.it.md)
