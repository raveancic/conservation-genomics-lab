# 11 — Joint variant calling

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

Il variant calling individuale del modulo 09 ha identificato le varianti di una singola capra. Ora utilizziamo gli allineamenti di tutti i 12 individui per inferire contemporaneamente varianti e genotipi in un unico VCF multisample.

Software: [SAMtools e BCFtools](https://www.htslib.org/). Esegui i comandi dalla radice del progetto nel terminale principale del Codespace, nell'ambiente `base`. Riapri il Codespace utilizzato nei moduli 00–10.

Gli output riportati in questi tre moduli provengono dal collaudo del dataset di riferimento; i risultati possono differire leggermente se si utilizza un BAM generato localmente o una versione diversa dei programmi. Se un comando fallisce, risolvi l'errore prima di proseguire.

## 1. Recupera il tuo campione

Aggiorna il repository per ottenere i nuovi tutorial, gli script e i metadati. Imposta `MY_GOAT` con il codice della capra che hai analizzato nel primo laboratorio (qui utilizziamo `IRCA-F2-5026` come esempio). Non è necessario ripetere l'allineamento.

La directory `results/joint/` sarà utilizzata anche nei moduli 12 e 13. Se contiene già risultati di un'analisi precedente, rinominala prima di iniziare una nuova esecuzione (ad esempio `mv results/joint results/joint.previous`, scegliendo una destinazione che non esiste). Non eliminare il tuo BAM originale in `results/alignment/`.

```bash
# Update the repository and define the laboratory variables
cd /workspaces/conservation-genomics-lab
git pull --ff-only

MY_GOAT=IRCA-F2-5026
REF=data/reference/goat.lab.fasta
ALIGNMENTS_URL=https://github.com/raveancic/conservation-genomics-lab/releases/download/alignments-v1.0

# Check the sample ID, reference and individual BAM
(
    set -euo pipefail
    awk -v sample="$MY_GOAT" 'NR>1 && $1==sample {n++} END {exit (n!=1)}' \
        data/metadata/goats/lab_samples.tsv
    test -s "$REF"
    test -s "${REF}.fai"
    test -s "results/alignment/${MY_GOAT}.marked.bam.bai"
    samtools quickcheck -v "results/alignment/${MY_GOAT}.marked.bam"
    echo "$MY_GOAT"
)
```

Il BAM personale è quello ordinato per coordinate, con i duplicati marcati, ottenuto nel modulo 07. Conserviamo anche il relativo indice BAI.

```bash
# Copy your own BAM and BAI into the joint analysis directory
mkdir -p results/joint/bam
cp "results/alignment/${MY_GOAT}.marked.bam" results/joint/bam/
cp "results/alignment/${MY_GOAT}.marked.bam.bai" results/joint/bam/
```

## 2. Scarica i BAM degli altri individui

La release [alignments-v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/alignments-v1.0) contiene i 12 BAM processati, i 12 indici BAI e un file di checksum. Scarichiamo soltanto gli altri 11 individui: il nostro BAM contribuisce direttamente all'analisi di popolazione.

Il ciclo legge gli identificativi da `lab_samples.tsv`; `continue` salta il nostro campione. I file vengono scaricati con un nome temporaneo `.part` e rinominati soltanto quando il download termina correttamente.

```bash
# Download the remaining individuals
(
    set -euo pipefail

    while read -r SAMPLE_ID; do
        if [[ "$SAMPLE_ID" == "$MY_GOAT" ]]; then
            continue
        fi

        echo "Downloading $SAMPLE_ID"

        for EXT in bam bam.bai; do
            FILE="${SAMPLE_ID}.marked.${EXT}"

            curl -fsSL --retry 3 \
                "$ALIGNMENTS_URL/$FILE" \
                -o "results/joint/bam/${FILE}.part"

            mv "results/joint/bam/${FILE}.part" \
                "results/joint/bam/$FILE"
        done
    done < <(awk 'NR>1 {print $1}' data/metadata/goats/lab_samples.tsv)
)
```

## 3. Verifica gli allineamenti

Scarica il manifest SHA256 e controlla i 22 file scaricati. Escludiamo il BAM personale e il suo indice dal confronto con i checksum della release: due BAM biologicamente equivalenti possono avere checksum diversi, ad esempio per i metadati dell'header.

```bash
# Download and verify release checksums
curl -fL "$ALIGNMENTS_URL/SHA256SUMS.alignments" \
    -o results/joint/bam/SHA256SUMS.alignments

(
    set -euo pipefail
    cd results/joint/bam

    awk -v sample="$MY_GOAT" \
        '$2 != sample".marked.bam" &&
         $2 != sample".marked.bam.bai"' \
        SHA256SUMS.alignments \
        | sha256sum -c -
)
```

Tutti i 22 file scaricati devono risultare `OK`. A questo punto costruisci la lista dei BAM da fornire a BCFtools. `samtools quickcheck` controlla l'header e la presenza del blocco di fine file; non è una validazione completa di tutti i record.

```bash
# Check BAM integrity and create the input list
samtools quickcheck -v results/joint/bam/*.marked.bam
ls results/joint/bam/*.marked.bam > results/joint/bamlist.txt

cat results/joint/bamlist.txt
wc -l results/joint/bamlist.txt
du -sh results/joint/bam/
```

```text
results/joint/bam/IRCA-F2-5026.marked.bam
results/joint/bam/IRCA-F2-5064.marked.bam
results/joint/bam/IRCA-F3-0597.marked.bam
results/joint/bam/IRCA-F3-0600.marked.bam
results/joint/bam/IRCA-I11-0001.marked.bam
results/joint/bam/IRCA-I11-0002.marked.bam
results/joint/bam/IRCA-I11-0003.marked.bam
results/joint/bam/IRCA-I6-5237.marked.bam
results/joint/bam/IRCA-K12-0005.marked.bam
results/joint/bam/IRCA-K7-0009.marked.bam
results/joint/bam/IRCA-M12-0008.marked.bam
results/joint/bam/IRCA-M7-0652.marked.bam
12 results/joint/bamlist.txt
445M    results/joint/bam/
```

Controlliamo anche che ogni BAM abbia un indice, un identificativo `SM` (sample) coerente con il nome del file e gli stessi segmenti di reference, nello stesso ordine e con le stesse lunghezze. BCFtools usa il campo `SM` dei read group per identificare gli individui.

```bash
# Validate BAM headers, indexes and sample IDs
(
    set -euo pipefail
    test "$(wc -l < results/joint/bamlist.txt)" -eq 12

    while IFS= read -r BAM; do
        SAMPLE_ID=$(basename "$BAM" .marked.bam)
        samtools quickcheck -v "$BAM"
        test -s "${BAM}.bai"

        SM=$(samtools view -H "$BAM" | awk -F '\t' '
            $1 == "@RG" {
                for (i=2; i<=NF; i++)
                    if ($i ~ /^SM:/) print substr($i,4)
            }' | sort -u)
        test "$SM" = "$SAMPLE_ID"

        diff <(cut -f 1,2 "${REF}.fai") \
             <(samtools view -H "$BAM" | awk -F '\t' '
                $1 == "@SQ" {
                    for (i=2; i<=NF; i++) {
                        if ($i ~ /^SN:/) sn=substr($i,4)
                        if ($i ~ /^LN:/) ln=substr($i,4)
                    }
                    print sn "\t" ln
                }')

        echo "$SAMPLE_ID OK"
    done < results/joint/bamlist.txt
)
```

<details>
<summary>Output del collaudo</summary>

```text
IRCA-F2-5026 OK
IRCA-F2-5064 OK
IRCA-F3-0597 OK
IRCA-F3-0600 OK
IRCA-I11-0001 OK
IRCA-I11-0002 OK
IRCA-I11-0003 OK
IRCA-I6-5237 OK
IRCA-K12-0005 OK
IRCA-K7-0009 OK
IRCA-M12-0008 OK
IRCA-M7-0652 OK
```

</details>

## 4. Joint variant calling

Utilizziamo gli stessi parametri del modulo 09. La differenza è `-b`, che fornisce a `mpileup` una lista di BAM. Il programma calcola le verosimiglianze dei genotipi per ciascun individuo; `call -m` utilizza un modello di inferenza multiallelico sui campioni analizzati insieme. `-v` conserva i siti varianti nel dataset.

L'analisi è limitata ai 39 intervalli core (3,9 Mb), con MAPQ e qualità delle basi minime pari a 20. Il limite di profondità predefinito è 250 per file di input. Gli individui sono trattati come diploidi.

```bash
# Perform joint variant calling
time (
    set -o pipefail

    bcftools mpileup \
        -Ou \
        -f "$REF" \
        -R data/metadata/goats/targets.core.lab.bed \
        -q 20 \
        -Q 20 \
        -a FORMAT/DP,FORMAT/AD \
        -b results/joint/bamlist.txt \
    | bcftools call \
        -mv \
        -Oz \
        -o results/joint/goats.joint.vcf.gz
)
```

```text
Note: none of --samples-file, --ploidy or --ploidy-file given, assuming all sites are diploid
[mpileup] 12 samples in 12 input files
[mpileup] maximum number of reads per input file set to -d 250

real    1m29.223s
user    1m29.464s
sys     0m1.035s
```

Nel collaudo sono stati necessari circa 89 secondi (90 secondi nel test con il BAM prodotto manualmente).

## 5. Esplora il VCF multisample

Indicizza il VCF e verifica il numero di campioni e di record.

```bash
# Index the VCF and inspect sample IDs and variant count
bcftools index -t results/joint/goats.joint.vcf.gz
bcftools query -l results/joint/goats.joint.vcf.gz
bcftools query -l results/joint/goats.joint.vcf.gz | wc -l
bcftools index -n results/joint/goats.joint.vcf.gz
```

```text
IRCA-F2-5026
IRCA-F2-5064
IRCA-F3-0597
IRCA-F3-0600
IRCA-I11-0001
IRCA-I11-0002
IRCA-I11-0003
IRCA-I6-5237
IRCA-K12-0005
IRCA-K7-0009
IRCA-M12-0008
IRCA-M7-0652
12
40419
```

```bash
# Generate variant statistics
bcftools stats results/joint/goats.joint.vcf.gz \
    > results/joint/goats.joint.stats.txt

grep '^SN' results/joint/goats.joint.stats.txt
```

```text
SN      0       number of samples:      12
SN      0       number of records:      40419
SN      0       number of no-ALTs:      0
SN      0       number of SNPs: 37027
SN      0       number of MNPs: 0
SN      0       number of indels:       3392
SN      0       number of others:       0
SN      0       number of multiallelic sites:   1044
SN      0       number of multiallelic SNP sites:       218
```

Rispetto ai 14.269 record del singolo individuo `IRCA-F2-5026`, abbiamo ora 40.419 record di varianti nel dataset comune. I siti multiallelici sono un sottoinsieme dei record, non una categoria da aggiungere al totale.

```bash
# Inspect genotypes of all individuals at the first variant sites
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT]\n' \
    results/joint/goats.joint.vcf.gz | head
```

<details>
<summary>Output del collaudo</summary>

```text
chr1_region2    1052    A       G       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1     0/0     0/0
chr1_region2    2684    G       T       0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    2769    G       A       0/0     1/1     1/1     0/1     0/0     ./.     0/0     0/0     0/0     0/0     0/1     1/1
chr1_region2    2779    C       T       0/1     0/0     0/0     0/0     0/0     ./.     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3451    T       G       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1
chr1_region2    3512    T       C       0/1     0/0     0/0     0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3516    T       C       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1     0/0     0/0
chr1_region2    3577    G       A       0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/1
chr1_region2    3608    G       A       0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
chr1_region2    3654    T       C       0/1     0/0     0/0     0/1     0/0     0/0     0/0     0/0     0/0     0/0     0/0     0/0
```

</details>

Le dodici colonne dei genotipi seguono l'ordine restituito da `bcftools query -l`. Per il sito `chr1_region2:2769` (REF=G, ALT=A):

| Campione | GT | Genotipo |
|---|---|---|
| IRCA-F2-5026 | 0/0 | G/G |
| IRCA-F2-5064 | 1/1 | A/A |
| IRCA-F3-0600 | 0/1 | G/A |
| IRCA-I11-0002 | ./. | Mancante |

Il joint calling consente di distinguere un genotipo omozigote reference (`0/0`) da un genotipo mancante (`./.`). Una semplice fusione dei VCF individuali di sole varianti non permette di interpretare in modo affidabile l'assenza di un record come `0/0`.

Il VCF contiene ancora varianti e genotipi candidati, non un dataset filtrato. Nel prossimo modulo selezioneremo gli SNP per l'analisi di popolazione.

---

[← Modulo precedente](../10_variant_exploration/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../12_variant_filtering/README.it.md)
