# 13 — Genetica di popolazioni: PCA

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

Utilizziamo gli SNP filtrati nel modulo 12 per esplorare la struttura genetica dei 12 individui di *Capra aegagrus* attraverso una Principal Component Analysis (PCA).

Software: [PLINK 1.9](https://www.cog-genomics.org/plink/1.9/), [BCFtools](https://www.htslib.org/) e [R/ggplot2](https://ggplot2.tidyverse.org/). Esegui i comandi dalla radice del progetto nell'ambiente `base`.

## 1. Prepara il VCF per PLINK

La nostra reference ridotta comprende 39 segmenti autosomici da 102 kb, con coordinate locali. Non sono 39 cromosomi biologici. Per evitare che due segmenti distinti dello stesso cromosoma vengano trattati come adiacenti durante il LD pruning, assegniamo a ciascun segmento un identificativo numerico distinto.

Conserviamo la mappa di corrispondenza e creiamo una copia del VCF con nomi numerici e identificativi SNP univoci basati su posizione e alleli. Il VCF filtrato originale rimane invariato.

```bash
mkdir -p results/joint/pca

# Check the PLINK version
plink --version

# Assign a numeric ID to each reference segment
awk 'BEGIN {OFS="\t"} {print $1, NR}' \
    data/reference/goat.lab.fasta.fai \
    > results/joint/pca/chromosome_map.tsv

head results/joint/pca/chromosome_map.tsv
```

Nel collaudo abbiamo utilizzato PLINK v1.9.0 (27 Sep 2026). La mappa assegna ad esempio il numero 7 a `chr5_region1`.

```bash
# Rename segments and assign unique SNP IDs
bcftools annotate \
    --rename-chrs results/joint/pca/chromosome_map.tsv \
    --set-id '%CHROM:%POS:%REF:%FIRST_ALT' \
    -Oz \
    -o results/joint/pca/goats.plink.vcf.gz \
    results/joint/filtering/goats.filtered.vcf.gz
```

## 2. Converti il VCF in formato PLINK

Il formato binario di PLINK comprende tre file:

| Estensione | Contenuto |
|---|---|
| `.bed` | Matrice binaria dei genotipi |
| `.bim` | Informazioni sugli SNP, posizioni e alleli |
| `.fam` | Identificativi e metadati degli individui |

`--chr-set 39 no-x no-y no-xy no-mt` definisce i 39 identificativi come autosomici ai fini computazionali. `--double-id` utilizza il codice del campione sia come family ID sia come individual ID; `--keep-allele-order` mantiene l'ordine degli alleli durante la conversione. Il file BED binario di PLINK non è il file BED testuale degli intervalli utilizzato per il variant calling.

```bash
# Convert VCF to PLINK binary format
plink \
    --vcf results/joint/pca/goats.plink.vcf.gz \
    --chr-set 39 no-x no-y no-xy no-mt \
    --double-id \
    --keep-allele-order \
    --make-bed \
    --threads 2 \
    --out results/joint/pca/goats
```

Estratto del log del collaudo:

```text
9565 variants loaded from .bim file.
12 samples (0 males, 0 females, 12 ambiguous) loaded from .fam.
...
Total genotyping rate is 0.951403.
9565 variants and 12 samples pass filters and QC.
Note: No phenotypes present.
```

Il tasso di genotipizzazione è 95,14%, cioè la frazione di genotipi non mancanti sull'intera matrice. I messaggi relativi al sesso e ai fenotipi sono normali: non abbiamo fornito queste informazioni e analizziamo esclusivamente segmenti autosomici.

## 3. Seleziona genotipi completi ed esegui LD pruning

Per ridurre l'influenza della missingness sulla PCA, manteniamo soltanto SNP genotipizzati in tutti i 12 individui (`--geno 0`). Manteniamo i filtri MAC ≥ 2 e MAF ≥ 0,05 come controllo aggiuntivo; con 12 individui diploidi completi, MAC ≥ 2 implica già MAF ≥ 2/24.

Il linkage disequilibrium (LD) è l'associazione non casuale degli alleli a loci diversi. SNP fortemente correlati possono dare un peso eccessivo ad alcune regioni nella PCA. Con `--indep-pairwise 50kb 1 0.2`, PLINK usa finestre da 50 kb, spostamento di uno SNP e soglia di correlazione allelica r² = 0,2 per il pruning.

Le stime di LD su soli 12 individui sono imprecise; questo è un criterio esplorativo per ridurre la ridondanza, non una garanzia di indipendenza globale tra tutti gli SNP.

```bash
# LD pruning using completely genotyped SNPs
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --geno 0 \
    --mac 2 \
    --maf 0.05 \
    --indep-pairwise 50kb 1 0.2 \
    --threads 2 \
    --out results/joint/pca/goats.ld.complete

wc -l results/joint/pca/goats.ld.complete.prune.*
```

PLINK salva gli identificativi degli SNP mantenuti in `goats.ld.complete.prune.in` e quelli rimossi dal pruning in `goats.ld.complete.prune.out`. Nel collaudo la lista degli SNP mantenuti conteneva 473 marker (verificato nel successivo log PCA). La lista `.prune.out` non include necessariamente i siti eliminati prima del pruning da `--geno`, MAC e MAF.

## 4. Calcola la PCA

La PCA rappresenta gli individui in un nuovo spazio di coordinate che sintetizza la variazione della matrice dei genotipi standardizzati per frequenza allelica. PC1 descrive la direzione con maggiore varianza, PC2 la seconda direzione ortogonale e così via.

Richiediamo tutti i 12 autovalori (`--pca 12`), per calcolare la frazione di varianza spiegata rispetto all'intero spettro. Con 12 individui e una matrice centrata ci aspettiamo al massimo 11 componenti non nulle.

```bash
# Compute PCA from the LD-pruned complete-case SNP set
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --extract results/joint/pca/goats.ld.complete.prune.in \
    --geno 0 \
    --mac 2 \
    --maf 0.05 \
    --pca 12 \
    --threads 2 \
    --out results/joint/pca/goats.pca.complete
```

Estratto del log del collaudo:

```text
--extract: 473 variants remaining.
...
Total genotyping rate is exactly 1.
0 variants removed due to missing genotype data (--geno).
0 variants removed due to minor allele threshold(s)
(--maf/--max-maf/--mac/--max-mac).
473 variants and 12 samples pass filters and QC.
Note: No phenotypes present.
Relationship matrix calculation complete.
Warning: Monomorphic variant(s) present; this implies GRM-destabilizing very
rare variants are also present.  You should almost certainly apply a MAF filter
and rerun this calculation, instead of using results from the current run.
--pca: Results saved to results/joint/pca/goats.pca.complete.eigenval and
results/joint/pca/goats.pca.complete.eigenvec .
```

Il warning sulle varianti monomorfiche è comparso nel collaudo nonostante il filtro MAC/MAF. Non ignoriamolo automaticamente: controlliamo le frequenze dei marker effettivamente utilizzati.

```bash
# Verify allele frequencies in the final PCA dataset
plink \
    --bfile results/joint/pca/goats \
    --chr-set 39 no-x no-y no-xy no-mt \
    --extract results/joint/pca/goats.ld.complete.prune.in \
    --freq \
    --out results/joint/pca/goats.complete.freq

awk 'NR>1 && $5==0 {n++} END {print "Monomorphic SNPs:", n+0}' \
    results/joint/pca/goats.complete.freq.frq
```

```text
Monomorphic SNPs: 0
```

Nel dataset di riferimento le frequenze non confermano il warning. Il log `--freq` riporta 473 varianti e genotyping rate pari a 1. Se il tuo controllo restituisce SNP monomorfici, o un genotyping rate inferiore a 1, verifica il filtraggio prima di interpretare la PCA. Non attribuiamo il warning a un bug specifico senza ulteriori verifiche.

```bash
# Inspect PCA coordinates and eigenvalues
cat results/joint/pca/goats.pca.complete.eigenvec
cat results/joint/pca/goats.pca.complete.eigenval
```

<details>
<summary>Output del collaudo</summary>

```text
IRCA-F2-5026 IRCA-F2-5026 -0.28369 -0.283216 0.200336 -0.337718 0.248685 -0.196505 -0.337156 -0.593129 0.0744884 -0.103424 -0.140025 -0.288675
IRCA-F2-5064 IRCA-F2-5064 -0.26016 -0.344793 -0.107534 0.41833 0.07817 -0.557167 0.416366 0.149911 -0.123963 -0.119992 -0.0373242 -0.288675
IRCA-F3-0597 IRCA-F3-0597 -0.26073 -0.275866 0.0500884 -0.00235863 -0.340999 0.233687 -0.497445 0.449218 -0.27832 -0.229162 0.141261 -0.288675
IRCA-F3-0600 IRCA-F3-0600 -0.328221 -0.253829 -0.190448 -0.0279411 -0.112799 0.525192 0.333664 -0.0878731 0.259843 0.481687 -0.0176826 -0.288675
IRCA-I11-0001 IRCA-I11-0001 0.432791 -0.0615231 -0.0705483 0.151857 0.129379 0.043405 -0.153262 -0.105497 -0.596672 0.451491 -0.290573 -0.288675
IRCA-I11-0002 IRCA-I11-0002 0.346599 -0.0818156 0.0446102 -0.181251 -0.0893738 -0.253267 -0.150329 0.403701 0.571422 0.137618 -0.389657 -0.288675
IRCA-I11-0003 IRCA-I11-0003 0.402254 -0.123387 -0.137171 -0.0261732 0.0277133 0.378638 0.292754 -0.151589 0.00834062 -0.666533 -0.151585 -0.288675
IRCA-I6-5237 IRCA-I6-5237 -0.152389 0.338118 0.285438 -0.556938 0.261832 -0.0085303 0.363048 0.325944 -0.281908 0.013785 0.0336372 -0.288675
IRCA-K12-0005 IRCA-K12-0005 0.38848 -0.110324 0.0966024 -0.103855 -0.198025 -0.183349 0.0603074 -0.156074 0.0748777 0.137267 0.779862 -0.288675
IRCA-K7-0009 IRCA-K7-0009 -0.156477 0.534478 -0.499833 -0.102644 -0.478083 -0.221017 -0.0482506 -0.222711 -0.0541812 -0.0543442 -0.104484 -0.288675
IRCA-M12-0008 IRCA-M12-0008 -0.0657353 0.371592 0.658778 0.499708 -0.168905 0.124013 0.0109909 -0.145329 0.130623 -0.0151939 -0.090135 -0.288675
IRCA-M7-0652 IRCA-M7-0652 -0.0627224 0.290566 -0.330319 0.268984 0.642406 0.114901 -0.290687 0.133428 0.215448 -0.033198 0.266706 -0.288675
1.55109
1.1147
0.90478
0.808583
0.78712
0.742722
0.658214
0.613781
0.581121
0.536936
0.494316
-1.55431e-15
```

</details>

Il file `.eigenvec` contiene FID, IID e le coordinate di ciascun individuo sulle componenti principali. `.eigenval` contiene gli autovalori. Il valore finale di circa −1,55 × 10⁻¹⁵ è numericamente zero. Il segno di un asse può invertirsi senza alterare la struttura relativa della PCA.

## 5. Metadati geografici dei campioni

Gli identificativi, le località e le coordinate di campionamento sono stati recuperati dai record originali di [ENA](https://www.ebi.ac.uk/ena/browser/home). La tabella `goats.population.tsv` aggiunge una classificazione didattica delle località in quattro macroregioni. Queste assegnazioni sono proposte geografiche, non cluster inferiti dalla PCA e non ancora verificate individualmente contro una tabella supplementare pubblicata.

```bash
# Inspect geographic metadata
column -t -s $'\t' data/metadata/goats/goats.population.tsv
```

<details>
<summary>Output del collaudo</summary>

```text
sample         run        accession     latitude           longitude          city                  locality     region
IRCA-F2-5026   ERR340344  SAMEA2065213  39.158 degrees     46.694 degrees     kalibar               Arasbaran    Iranian Azerbaijan
IRCA-F2-5064   ERR340343  SAMEA2065214  39.246 degrees     46.843 degrees     kalibar               Arasbaran    Iranian Azerbaijan
IRCA-F3-0597   ERR340336  SAMEA2065216  38.882 degrees     46.657 degrees     kalibar               arasbaran    Iranian Azerbaijan
IRCA-F3-0600   ERR340342  SAMEA2065217  38.92 degrees      46.87 degrees      kalibar               arasbaran    Iranian Azerbaijan
IRCA-I11-0001  ERR340333  SAMEA2065221  34.598 degrees     48.201 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I11-0002  ERR340329  SAMEA2065222  34.595 degrees     48.208 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I11-0003  ERR340341  SAMEA2065223  34.6 degrees       48.208 degrees     Kangavar              Khan Gormaz  Zagros
IRCA-I6-5237   ERR340331  SAMEA2065224  37.16 degrees      48.39 degrees      ardebil               karnagh      Alborz
IRCA-K12-0005  ERR340335  SAMEA2065225  34.209 degrees     49.048 degrees     Malayer               Lashgar Dar  Zagros
IRCA-K7-0009   ERR340338  SAMEA2065226  36.679409 degrees  49.368903 degrees  Manjil                Tarom sofla  Alborz
IRCA-M12-0008  ERR340348  SAMEA2065227  34.178 degrees     50.344 degrees     arak                  khomein      Markazi
IRCA-M7-0652   ERR340328  SAMEA2065421  36.650299 degrees  50.265433 degrees  moalem kalaye Qazvin  Alamout      Alborz
```

</details>

## 6. Visualizza la PCA: My goat

Lo script R [`scripts/plot_goat_pca.R`](../../scripts/plot_goat_pca.R) associa i campioni ai metadati geografici, calcola la varianza spiegata da ciascuna componente (autovalore diviso per la somma degli autovalori) e produce un grafico PC1–PC2.

Imposta il codice della tua capra (lo stesso utilizzato nel modulo 11). Ogni punto rappresenta un individuo; il colore indica la macroregione geografica proposta. Il tuo individuo mantiene il colore della propria regione ma viene evidenziato con un rombo e la label `My goat`.

```bash
# Select your own goat and generate the personalised plot
MY_GOAT=IRCA-F2-5026
Rscript scripts/plot_goat_pca.R "$MY_GOAT"
```

```text
Selected individual: IRCA-F2-5026
PC1: 17.64 %
PC2: 12.68 %
Plot saved to: results/joint/pca/IRCA-F2-5026.pca.png
```

Apri il file PNG dall'Explorer di VS Code. Nel collaudo PC1 e PC2 spiegano complessivamente il 30,32% della varianza. I quattro individui assegnati agli Zagros si separano lungo PC1, mentre PC2 distingue soprattutto gli individui di Arasbaran da quelli delle altre località settentrionali e centrali.

Il risultato suggerisce una struttura genetica associata alla geografia, ma non dimostra l'esistenza di quattro popolazioni distinte. Abbiamo 12 individui, regioni genomiche selezionate e 473 marker dopo il pruning; la PCA è esplorativa. Il segnale principale nel collaudo è rimasto simile anche escludendo `chr5_region1` (457 SNP), la regione ad alta copertura osservata nel modulo 08.

**Discussione:** dove si colloca il tuo individuo rispetto agli altri? La struttura genetica è coerente con le località di campionamento? Quali limiti derivano dalle dimensioni del campione e dalla scelta dei marker? Per definire unità di conservazione servirebbero ulteriori dati e analisi, oltre alla PCA.

## 7. Salva i risultati

Conserva i file finali prima di fermare il Codespace. Puoi scaricarli dall'Explorer di VS Code (clic destro → Download).

```bash
# Locate the final results
ls -lh \
    results/joint/goats.joint.vcf.gz* \
    results/joint/goats.joint.stats.txt \
    results/joint/filtering/goats.filtered.vcf.gz* \
    results/joint/filtering/goats.filtered.stats.txt \
    results/joint/pca/chromosome_map.tsv \
    results/joint/pca/goats.ld.complete.prune.in \
    results/joint/pca/goats.pca.complete.eigenvec \
    results/joint/pca/goats.pca.complete.eigenval \
    "results/joint/pca/${MY_GOAT}.pca.png"
```

Mantieni anche il tuo BAM personale e il suo BAI in `results/alignment/`. Se il server Python dei report QC è ancora attivo, interrompilo con `Ctrl+C` nel relativo terminale. Ferma il Codespace quando hai terminato e non eliminarlo prima di aver salvato i dati necessari.

Il laboratorio ha così seguito il percorso dai FASTQ alla struttura genetica di popolazione attraverso allineamento, variant calling, filtraggio e PCA.

---

[← Modulo precedente](../12_variant_filtering/README.it.md) | [Indice dei tutorial](../README.it.md)
