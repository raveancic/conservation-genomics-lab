
# 04 — Controllo di qualità con FastQC

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Controllo di qualità delle reads

[FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/)
permette di valutare la qualità dei dati di sequenziamento
prima di procedere con il trimming e l'allineamento.

```bash
THREADS=2          # Number of threads
echo "$R1"         # Check the R1 FASTQ path
echo "$R2"         # Check the R2 FASTQ path
```

Se i percorsi dei file FASTQ non vengono visualizzati,
ridefinire le variabili del [modulo 02](../02_data_download/README.it.md).

```bash
# Run FastQC on the original paired-end reads
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/raw \
    "$R1" "$R2"

ll results/qc/raw/  # Inspect the generated reports
```

| Parametro | Descrizione |
| --- | --- |
| `time` | Misura il tempo di esecuzione |
| `-t` | Numero di thread utilizzati da FastQC |
| `--outdir` | Directory in cui salvare i report |
| `$R1` e `$R2` | File FASTQ da analizzare |

<details>
<summary>Output — File generati da FastQC</summary>

```text
IRCA-F2-5026_R1_fastqc.html
IRCA-F2-5026_R1_fastqc.zip
IRCA-F2-5026_R2_fastqc.html
IRCA-F2-5026_R2_fastqc.zip
```

</details>

Per ciascun file FASTQ vengono generati:

- Un report HTML per la visualizzazione dei risultati.
- Un archivio ZIP contenente i dati e le statistiche
  utilizzabili da altri software, come MultiQC.

Nel nostro test, FastQC ha richiesto circa 9,5 secondi.

## 2. Visualizzazione dei report HTML

Per visualizzare i report nel browser utilizziamo
un semplice server HTTP di [Python](https://www.python.org/).

Aprire un **secondo terminale** dalla radice del progetto
selezionando **Terminal → New Terminal**.

```bash
# Start a local HTTP server to display quality reports
python -m http.server 8000 \
    --bind 127.0.0.1 \
    --directory results/qc
```

| Parametro | Descrizione |
| --- | --- |
| `-m http.server` | Avvia il modulo HTTP server di Python |
| `8000` | Porta utilizzata dal server |
| `--bind 127.0.0.1` | Limita l'accesso diretto al server alla macchina locale |
| `--directory` | Directory contenente i file da visualizzare |

In GitHub Codespaces:

1. Selezionare la scheda **PORTS**.
2. Individuare la porta `8000`.
3. Verificare che la visibilità sia impostata su **Private**.
4. Selezionare **Open in Browser** (icona del globo).
5. Aprire la directory `raw/`.
6. Aprire uno dei due report `_fastqc.html`.

Se la porta non viene rilevata automaticamente,
selezionare **Forward a Port** e inserire `8000`.

<details>
<summary>Output di esempio — Server HTTP</summary>

```text
127.0.0.1 - - [10/Dec/2026 16:30:50] "GET / HTTP/1.1" 200 -
127.0.0.1 - - [10/Dec/2026 16:30:50] code 404, message File not found
127.0.0.1 - - [10/Dec/2026 16:30:50] "GET /favicon.ico HTTP/1.1" 404 -
```

Il codice HTTP `200` indica che la richiesta è stata
completata correttamente.

Il codice `404` relativo a `favicon.ico` indica soltanto
l'assenza dell'icona della pagina web e può essere ignorato.

</details>

**Lasciare il server attivo nel secondo terminale**
e utilizzare il terminale originale per continuare le analisi.

Lo stesso server verrà utilizzato per visualizzare
i report di fastp e MultiQC nei moduli successivi.

## 3. Interpretazione dei report FastQC

FastQC analizza diverse caratteristiche delle reads
per identificare potenziali problemi nei dati di sequenziamento.

| Modulo FastQC | Informazione |
| --- | --- |
| Basic Statistics | Statistiche generali del sequenziamento |
| Per base sequence quality | Qualità delle basi lungo le reads |
| Per sequence quality scores | Distribuzione della qualità media delle reads |
| Per base sequence content | Frequenza dei nucleotidi lungo le reads |
| Per sequence GC content | Distribuzione del contenuto GC |
| Per base N content | Frequenza delle basi indeterminate lungo le reads |
| Sequence length distribution | Distribuzione della lunghezza delle reads |
| Sequence Duplication Levels | Livelli di duplicazione delle sequenze |
| Overrepresented sequences | Sequenze sovrarappresentate |
| Adapter Content | Presenza di sequenze di adattatori |

FastQC classifica i risultati dei singoli moduli come:

- **PASS** — nessuna anomalia rilevata.
- **WARN** — possibile anomalia da approfondire.
- **FAIL** — anomalia rispetto alle soglie definite dal software.

Un risultato WARN o FAIL non implica necessariamente
che i dati siano di scarsa qualità: deve essere interpretato
in relazione alle caratteristiche del dataset.

## 4. Confronto tra R1 e R2

Confrontare i report dei due file FASTQ, osservando:

- Qualità delle basi lungo le reads.
- Distribuzione della lunghezza delle reads.
- Presenza di adattatori residui.
- Distribuzione del contenuto GC.
- Frequenza e distribuzione delle basi indeterminate (`N`).

Nel modulo precedente abbiamo osservato:

| Parametro | R1 | R2 |
| --- | ---: | ---: |
| Basi con qualità ≥ Q30 | 92,60% | 92,62% |
| Lunghezza media | 99,6 bp | 98,6 bp |
| Contenuto GC | 40,51% | 40,71% |
| Numero di basi N | 152.402 | 127 |
| Percentuale di basi N | 0,481% | 0,0004% |

In particolare, utilizzare il grafico **Per base N content**
per verificare se le basi indeterminate di R1
sono distribuite lungo le reads o concentrate
in specifiche posizioni.

I dati depositati in ENA sembrano essere già stati
sottoposti a preprocessing. Di conseguenza,
il successivo trimming potrebbe produrre differenze modeste.

---

[← 03 — Esplorazione dei FASTQ](../03_fastq_exploration/README.it.md) | [Indice dei tutorial](../README.it.md) | [05 — Trimming delle reads →](../05_read_trimming/README.it.md)
