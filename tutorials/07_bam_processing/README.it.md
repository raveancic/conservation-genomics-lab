
# 07 — Processamento BAM: ordinamento, mate e duplicati

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

## 1. Ordinamento delle reads per nome

Prima di identificare i potenziali duplicati,
è necessario processare il file BAM ottenuto
nel modulo 06 utilizzando [SAMtools](https://www.htslib.org/).

L'ordinamento per nome permette di raggruppare
i record con lo stesso identificativo (QNAME),
avvicinando R1 e R2 appartenenti allo stesso frammento.

```bash
# Sort alignment records by read name
time samtools sort -n \
    -o results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.bam

# Check the generated BAM file
ll results/alignment/${SAMPLE}.namesort.bam

# Check the sorting order
samtools view -H results/alignment/${SAMPLE}.namesort.bam | grep '^@HD'
```

| Parametro | Descrizione |
| --- | --- |
| `sort` | Ordinamento dei record di allineamento |
| `-n` | Ordinamento naturale per nome della read |
| `-o` | Nome del file di output |

Output:

```text
-rw-rw-rw- 1 mambauser mambauser 67M Dec 10 17:46 results/alignment/IRCA-F2-5026.namesort.bam
@HD     VN:1.5  SO:queryname    SS:queryname:natural
```

Il campo `SO` (Sorting Order) nell'header del BAM
indica il criterio di ordinamento dichiarato.

| Campo | Descrizione |
| --- | --- |
| `SO:queryname` | Ordinamento per nome della read |
| `SS:queryname:natural` | Ordinamento naturale degli identificativi |

Possiamo visualizzare i primi dieci record,
mostrando soltanto i primi quattro campi del BAM:

```bash
# Inspect the first ten alignment records
samtools view results/alignment/${SAMPLE}.namesort.bam \
    | head -n 10 | cut -f 1-4
```

<details>
<summary>Output — Record ordinati per nome (estratto)</summary>

```text
ERR340344.123   99      chr22_region2   45209
ERR340344.123   147     chr22_region2   45645
ERR340344.3666  83      chr24_region2   48560
ERR340344.3666  163     chr24_region2   48334
ERR340344.3683  83      chr25_region2   18031
ERR340344.3683  163     chr25_region2   17864
```

</details>

I record con lo stesso QNAME sono raggruppati,
indipendentemente dalla loro posizione sulla reference.

## 2. Aggiornamento delle informazioni relative ai mate

Il comando `fixmate` utilizza le informazioni
relative alle due reads dello stesso frammento
per aggiornare i campi che descrivono il loro
allineamento reciproco.

```bash
# Update mate information and add mate scores
time samtools fixmate -m \
    results/alignment/${SAMPLE}.namesort.bam \
    results/alignment/${SAMPLE}.fixmate.bam

# Check the generated BAM file
ll results/alignment/${SAMPLE}.fixmate.bam

# Check the sorting order
samtools view -H results/alignment/${SAMPLE}.fixmate.bam | grep '^@HD'
```

<details>
<summary>Output — SAMtools fixmate</summary>

```text
real    0m5.511s
user    0m4.082s
sys     0m0.124s
-rw-rw-rw- 1 mambauser mambauser 69M Dec 10 17:53 results/alignment/IRCA-F2-5026.fixmate.bam
@HD     VN:1.5  SO:queryname    SS:queryname:natural
```

</details>

| Campo o TAG | Descrizione |
| --- | --- |
| `RNEXT` | Sequenza di riferimento del mate |
| `PNEXT` | Posizione di allineamento del mate |
| `TLEN` | Lunghezza del frammento osservata sull'allineamento |
| `FLAG` | Informazioni relative allo stato del mate |
| `MC` | CIGAR del mate |
| `MQ` | Mapping quality del mate |
| `ms` | Punteggio del mate basato sulla qualità delle basi |

Il parametro `-m` aggiunge il TAG `ms` (mate score),
utilizzato successivamente da `markdup` per
selezionare il rappresentante tra i potenziali duplicati.

Il BAM rimane ordinato per nome (`SO:queryname`).
L'aumento della dimensione da 67 a 69 MiB è compatibile
con l'aggiunta di informazioni ai record BAM.

### Confronto delle informazioni prima e dopo fixmate

Confrontiamo i TAG opzionali prima e dopo `fixmate`.

```bash
# Inspect optional TAGs before fixmate
samtools view -f 3 results/alignment/${SAMPLE}.namesort.bam \
    | head -n 5 | cut -f 1,12-

# Inspect optional TAGs after fixmate
samtools view -f 3 results/alignment/${SAMPLE}.fixmate.bam \
    | head -n 5 | cut -f 1,12-
```

| Parametro | Descrizione |
| --- | --- |
| `-f 3` | Seleziona i record con i FLAG paired e properly paired |
| `head -n 5` | Mostra i primi cinque record |
| `cut -f 1,12-` | Mostra il QNAME e tutti i TAG opzionali |

Il confronto conferma che i TAG `MC` e `MQ` erano
già presenti negli allineamenti prodotti da BWA.

Il comando `fixmate -m` aggiunge il TAG `ms:i:`,
calcolato come somma dei Phred score delle basi
del mate con qualità maggiore o uguale a Q15.

Questo punteggio viene utilizzato da `markdup`
per selezionare il frammento con la migliore
qualità complessiva tra i potenziali duplicati.

`fixmate` non effettua un nuovo allineamento
e non corregge le sequenze nucleotidiche delle reads.

## 3. Ordinamento per coordinate genomiche

Una volta aggiornate le informazioni relative ai mate,
gli allineamenti vengono ordinati per sequenza
di riferimento e posizione genomica.

```bash
# Sort alignment records by genomic coordinates
time samtools sort \
    -o results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.fixmate.bam

# Check the generated BAM file
ll results/alignment/${SAMPLE}.sorted.bam

# Check the sorting order
samtools view -H results/alignment/${SAMPLE}.sorted.bam | grep '^@HD'
```

File generato (dimensione osservata nel test):

```text
53M  IRCA-F2-5026.sorted.bam
```

Output dell'header:

```text
@HD     VN:1.5  SO:coordinate
```

Il campo `SO:coordinate` indica che il BAM è
dichiarato come ordinato per coordinate genomiche.

Possiamo visualizzare i primi dieci record
per osservare il nuovo ordinamento:

```bash
# Inspect the first ten coordinate-sorted records
samtools view results/alignment/${SAMPLE}.sorted.bam \
    | head -n 10 | cut -f 1-4
```

<details>
<summary>Output — Record ordinati per coordinate</summary>

```text
ERR340344.19089812      121     chr1_region2    1
ERR340344.19089812      181     chr1_region2    1
ERR340344.46904259      117     chr1_region2    1
ERR340344.46904259      185     chr1_region2    1
ERR340344.75545235      121     chr1_region2    1
ERR340344.75545235      181     chr1_region2    1
ERR340344.80481634      121     chr1_region2    1
ERR340344.80481634      181     chr1_region2    1
ERR340344.138473366     117     chr1_region2    1
ERR340344.138473366     185     chr1_region2    1
```

</details>

| Campo | Descrizione |
| --- | --- |
| 1 — QNAME | Identificativo della read |
| 2 — FLAG | Informazioni relative all'allineamento |
| 3 — RNAME | Sequenza di riferimento |
| 4 — POS | Posizione genomica |

I record sono ordinati secondo l'ordine delle sequenze
di riferimento nell'header (`@SQ`) e, all'interno di
ciascuna sequenza, secondo la posizione (`POS`).
I primi dieci record appartengono tutti a `chr1_region2`
e presentano `POS = 1`, ma non tutti sono necessariamente
allineati: alcuni FLAG indicano reads non mappate
con coordinate assegnate in base al mate.

L'ordinamento per coordinate può facilitare la compressione
del BAM, poiché record con caratteristiche simili
si trovano vicini all'interno del file.

### Ordinamento per nome e per coordinate

| Ordinamento | Criterio | Utilizzo |
| --- | --- | --- |
| Read name | Identificativo della read | Aggiornamento delle informazioni sui mate |
| Coordinate | Sequenza di riferimento e posizione | Identificazione dei duplicati e indicizzazione |

L'ordinamento non riallinea le reads, ma modifica
l'ordine dei record all'interno del file.
Il controllo dell'header verifica l'ordinamento dichiarato;
la visualizzazione dei primi record ne mostra un esempio.

## 4. Identificazione e marcatura dei duplicati

Durante la preparazione delle librerie di sequenziamento,
l'amplificazione mediante PCR può generare più copie
della stessa molecola originale di DNA.

Queste copie non rappresentano osservazioni indipendenti
della molecola e possono influenzare le analisi successive,
come la stima della copertura e il variant calling.

SAMtools `markdup` identifica potenziali duplicati
confrontando le coordinate delle estremità dei frammenti,
l'orientamento delle reads e le informazioni sui mate.
Tra i potenziali duplicati viene selezionato un rappresentante
in base ai punteggi di qualità delle basi.

```bash
# Identify and mark potential duplicate reads
time samtools markdup -s \
    results/alignment/${SAMPLE}.sorted.bam \
    results/alignment/${SAMPLE}.marked.bam

# Check the generated BAM file
ll results/alignment/${SAMPLE}.marked.bam

# Check the sorting order
samtools view -H results/alignment/${SAMPLE}.marked.bam | grep '^@HD'
```

Il parametro `-s` visualizza le statistiche.
Non utilizziamo `-r`, quindi i duplicati non vengono
eliminati fisicamente dal BAM, ma identificati
attraverso il FLAG `0x400` (decimale 1024).

<details>
<summary>Output completo — SAMtools markdup</summary>

```text
COMMAND: samtools markdup -s results/alignment/IRCA-F2-5026.sorted.bam results/alignment/IRCA-F2-5026.marked.bam
READ: 637996
WRITTEN: 637996
EXCLUDED: 15284
EXAMINED: 622712
PAIRED: 608590
SINGLE: 14122
DUPLICATE PAIR: 20350
DUPLICATE SINGLE: 8982
DUPLICATE PAIR OPTICAL: 0
DUPLICATE SINGLE OPTICAL: 0
DUPLICATE NON PRIMARY: 0
DUPLICATE NON PRIMARY OPTICAL: 0
DUPLICATE PRIMARY TOTAL: 29332
DUPLICATE TOTAL: 29332
ESTIMATED_LIBRARY_SIZE: 4448137

real    0m4.734s
user    0m3.896s
sys     0m0.109s
```

</details>

### Interpretazione delle statistiche

| Parametro | Valore | Descrizione |
| --- | ---: | --- |
| READ | 637.996 | Record letti dal BAM |
| WRITTEN | 637.996 | Record scritti nel BAM |
| EXCLUDED | 15.284 | Record esclusi dalla ricerca dei duplicati |
| EXAMINED | 622.712 | Record esaminati |
| PAIRED | 608.590 | Record esaminati come parte di una coppia |
| SINGLE | 14.122 | Record esaminati individualmente |
| DUPLICATE PAIR | 20.350 | Reads duplicate appartenenti a coppie |
| DUPLICATE SINGLE | 8.982 | Reads duplicate identificate individualmente |
| DUPLICATE TOTAL | 29.332 | Record marcati come duplicati |
| ESTIMATED_LIBRARY_SIZE | 4.448.137 | Stima della complessità della libreria |

La percentuale di duplicati rispetto al numero totale
di record nel BAM è:

```text
(29332 / 637996) × 100 = 4.60%
```

Rispetto ai soli record esaminati:

```text
(29332 / 622712) × 100 = 4.71%
```

Attenzione: `DUPLICATE PAIR` conta le singole reads
appartenenti a coppie duplicate, non il numero di coppie.
Il numero di record letti e scritti è identico:
nessun record è stato eliminato dal BAM.

### Verifica della marcatura dei duplicati

Contiamo direttamente i record marcati come duplicati
prima e dopo `markdup`.

```bash
# Count duplicate records before duplicate marking
samtools view -c -f 1024 results/alignment/${SAMPLE}.sorted.bam

# Count duplicate records after duplicate marking
samtools view -c -f 1024 results/alignment/${SAMPLE}.marked.bam
```

| Parametro | Descrizione |
| --- | --- |
| `-c` | Conta i record invece di visualizzarli |
| `-f 1024` | Seleziona i record con il FLAG duplicato |

Ci aspettiamo 0 prima della marcatura (se non erano già
presenti flag duplicato) e 29.332 dopo, in accordo con
le statistiche di `markdup`.

Possiamo inoltre visualizzare alcuni record duplicati:

```bash
# Inspect duplicate alignment records
samtools view -f 1024 results/alignment/${SAMPLE}.marked.bam \
    | head -n 5 | cut -f 1-9
```

<details>
<summary>Output — Record marcati come duplicati</summary>

```text
ERR340344.13876241      1145    chr1_region2    159     60      85M       =       159     0
ERR340344.44299618      1123    chr1_region2    1083    60      100M      =       1436    427
ERR340344.44299618      1171    chr1_region2    1436    60      74M       =       1083    -427
ERR340344.147456119     1097    chr1_region2    1844    60      101M      =       1844    0
ERR340344.52025598      1187    chr1_region2    2529    60      101M      =       2710    280
```

</details>

Tutti i record visualizzati presentano il bit `0x400`
nel campo FLAG. Ad esempio, per le due reads con QNAME
`ERR340344.44299618`:

```text
99  + 1024 = 1123
147 + 1024 = 1171
```

Il FLAG conserva gli altri bit e indica che il record
è stato marcato come duplicato.

Verifichiamo infine che il numero complessivo
di record non sia cambiato:

```bash
# Count all alignment records before duplicate marking
samtools view -c results/alignment/${SAMPLE}.sorted.bam

# Count all alignment records after duplicate marking
samtools view -c results/alignment/${SAMPLE}.marked.bam
```

Output atteso, sulla base di `READ` e `WRITTEN`:

```text
637996
637996
```

### Duplicati PCR e duplicati ottici

La coincidenza delle coordinate di allineamento
permette di identificare potenziali duplicati,
ma non dimostra necessariamente che derivino
dall'amplificazione della stessa molecola.

In questo esercizio non abbiamo attivato la classificazione
dei duplicati ottici (`-d`). Inoltre, i nomi delle reads
utilizzate non contengono le coordinate ottiche originali.
I valori pari a zero nei campi `OPTICAL` non indicano
quindi necessariamente l'assenza di duplicati ottici.

Per ulteriori informazioni:
[SAMtools duplicate marking](https://www.htslib.org/algorithms/duplicate.html).

## 5. Indicizzazione e verifica del BAM finale

L'indicizzazione di un BAM ordinato per coordinate
permette di accedere direttamente agli allineamenti
presenti in specifiche regioni genomiche,
senza leggere l'intero file.

```bash
# Index the coordinate-sorted BAM
samtools index results/alignment/${SAMPLE}.marked.bam

# Perform a basic integrity check
samtools quickcheck -v results/alignment/${SAMPLE}.marked.bam

# Check the final BAM and its index
ll results/alignment/${SAMPLE}.marked.bam*

# Inspect the generated alignment files
ll results/alignment/
```

Il comando `quickcheck` verifica la presenza di un header
valido e del marcatore di fine file. Se il controllo
viene superato, non produce output. Non si tratta
tuttavia di una verifica esaustiva di tutti i record.

<details>
<summary>Output — File generati durante il processamento (collaudo precedente)</summary>

```text
total 512M
drwxrwxrwx+ 2 mambauser mambauser 4.0K Dec 10 12:52 .
drwxrwxrwx+ 6 mambauser root      4.0K Dec 10 12:35 ..
-rw-rw-rw-  1 mambauser mambauser  67M Dec 10 17:23 IRCA-F2-5026.bam
-rw-rw-rw-  1 mambauser mambauser 2.4K Dec 10 12:52 IRCA-F2-5026.coverage.tsv
-rw-rw-rw-  1 mambauser mambauser  69M Dec 10 17:42 IRCA-F2-5026.fixmate.bam
-rw-rw-rw-  1 mambauser mambauser  53M Dec 10 17:42 IRCA-F2-5026.marked.bam
-rw-rw-rw-  1 mambauser mambauser  14K Dec 10 17:43 IRCA-F2-5026.marked.bam.bai
-rw-rw-rw-  1 mambauser mambauser  67M Dec 10 17:42 IRCA-F2-5026.namesort.bam
-rw-rw-rw-  1 mambauser mambauser 205M Dec 10 17:23 IRCA-F2-5026.sam
-rw-rw-rw-  1 mambauser mambauser  53M Dec 10 17:42 IRCA-F2-5026.sorted.bam
```

</details>

Il file `.coverage.tsv` era già presente durante
il collaudo e verrà generato nel modulo 08.

### Accesso diretto a una regione genomica

Una volta generato l'indice BAM (`.bai`), possiamo
recuperare gli allineamenti che si sovrappongono
a una specifica regione della reference.

```bash
# Retrieve alignments from a specific genomic interval
samtools view results/alignment/${SAMPLE}.marked.bam \
    chr22_region2:45000-46000 | head -n 5
```

<details>
<summary>Output — Allineamenti nella regione selezionata (primi nove campi)</summary>

```text
ERR340344.47468185      163     chr22_region2   44908   60      101M      =       45129   322
ERR340344.52506761      1123    chr22_region2   44911   60      100M      =       45052   242
ERR340344.65014578      99      chr22_region2   44911   60      101M      =       45052   242
ERR340344.26861817      99      chr22_region2   44915   60      101M      =       45244   428
ERR340344.1322633       99      chr22_region2   44929   60      101M      =       45229   401
```

</details>

Le coordinate `45000-46000` sono relative alla reference
ridotta del laboratorio e sono espresse in formato
1-based inclusive.

SAMtools recupera gli allineamenti che si sovrappongono
all'intervallo, non soltanto quelli che iniziano al suo
interno. Ad esempio, il primo record inizia a 44908
con CIGAR `101M` e termina a:

```text
44908 + 101 - 1 = 45008
```

L'allineamento si sovrappone quindi alla regione selezionata.
Tra i record recuperati sono presenti anche reads marcate
come duplicati (ad esempio FLAG 1123), poiché non abbiamo
applicato alcun filtro.

Possiamo anche contare tutti i record che si sovrappongono
alla stessa regione:

```bash
# Count alignment records overlapping the selected interval
samtools view -c results/alignment/${SAMPLE}.marked.bam \
    chr22_region2:45000-46000
```

Queste operazioni sfruttano l'indice BAM per accedere
direttamente alla regione richiesta (random access),
senza scorrere sequenzialmente tutti gli allineamenti.

## 6. Riepilogo del processamento

| File | Dimensione | Descrizione | Sorting Order (SO) |
| --- | ---: | --- | --- |
| `.sam` | 205 MiB | Allineamenti in formato testuale | `unsorted` |
| `.bam` | 67 MiB | Allineamenti in formato binario compresso | `unsorted` |
| `.namesort.bam` | 67 MiB | BAM ordinato per nome | `queryname` |
| `.fixmate.bam` | 69 MiB | BAM con informazioni sui mate aggiornate | `queryname` |
| `.sorted.bam` | 53 MiB | BAM ordinato per coordinate | `coordinate` |
| `.marked.bam` | 53 MiB | BAM con duplicati marcati | `coordinate` |
| `.marked.bam.bai` | 14 KiB | Indice del BAM finale | — |

### Workflow

```text
SAM
 │
 ├── samtools view -b
 ▼
BAM
 │
 ├── samtools sort -n
 ▼
namesort.bam
 │
 ├── samtools fixmate -m
 ▼
fixmate.bam
 │
 ├── samtools sort
 ▼
sorted.bam
 │
 ├── samtools markdup -s
 ▼
marked.bam
 │
 ├── samtools index
 ▼
marked.bam + marked.bam.bai
```

Conserviamo i file intermedi per poter esplorare
i diversi passaggi del processamento durante il laboratorio.

Il file `IRCA-F2-5026.marked.bam` e il relativo indice
saranno utilizzati per le analisi successive.

---

[← 06 — Allineamento delle reads](../06_read_alignment/README.it.md) | [Indice dei tutorial](../README.it.md) | [08 — Statistiche di allineamento →](../08_alignment_statistics/README.it.md)
