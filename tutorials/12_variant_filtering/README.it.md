# 12 — Filtraggio delle varianti e dei genotipi

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

Prima di calcolare la PCA selezioniamo un insieme di SNP e genotipi con supporto sufficiente. Utilizziamo [BCFtools](https://www.htslib.org/) e il VCF multisample prodotto nel modulo 11. Esegui i comandi dalla radice del progetto, nell'ambiente `base`.

I filtri sono scelti per questa esercitazione esplorativa, non sono soglie universali. Nessun individuo viene rimosso.

## 1. Seleziona gli SNP biallelici

Conserviamo soltanto SNP con due alleli (`-m2 -M2`), escludendo indel e altre tipologie di varianti (`-v snps`). Richiediamo inoltre una qualità del sito `QUAL` ≥ 30. QUAL misura il supporto per la presenza di una variante, non l'affidabilità di ciascun genotipo.

```bash
mkdir -p results/joint/filtering

# Select biallelic SNPs with QUAL >= 30
bcftools view \
    -m2 -M2 -v snps \
    -i 'QUAL>=30' \
    -Oz \
    -o results/joint/filtering/goats.snps.vcf.gz \
    results/joint/goats.joint.vcf.gz

bcftools index -t results/joint/filtering/goats.snps.vcf.gz
bcftools index -n results/joint/filtering/goats.snps.vcf.gz
```

```text
32375
```

## 2. Filtra i singoli genotipi

La profondità `FORMAT/DP` si riferisce al singolo individuo in una posizione. Utilizziamo il plugin `+setGT` per impostare a mancante (`./.`) i genotipi con DP inferiore a 5 o non disponibile. L'operatore `|` nella condizione agisce a livello di singolo campione; non viene eliminato l'intero sito.

Esempio schematico: un genotipo `1/1` con DP=3 diventa `./.`, mentre un genotipo `0/1` con DP=12 viene conservato.

```bash
# Mask low-depth genotypes
bcftools +setGT \
    results/joint/filtering/goats.snps.vcf.gz \
    -Oz \
    -o results/joint/filtering/goats.masked.vcf.gz \
    -- -t q -n . -i 'FMT/DP<5 | FMT/DP="."' 
```

```text
Filled 141320 alleles
```

Il messaggio del plugin riporta il numero di alleli trattati, non il numero di SNP rimossi o necessariamente il numero di genotipi diventati mancanti per la prima volta.

## 3. Ricalcola le annotazioni alleliche

Dopo la modifica dei genotipi, i conteggi allelici originali non descrivono più necessariamente il dataset. Il plugin `+fill-tags` aggiorna le annotazioni a partire dai genotipi correnti.

| Campo | Significato |
|---|---|
| AC | Numero di copie dell'allele ALT nei genotipi chiamati |
| AN | Numero totale di alleli chiamati |
| MAF | Frequenza dell'allele meno frequente |
| F_MISSING | Frazione di genotipi mancanti |

```bash
# Recalculate allele counts and missingness
bcftools +fill-tags \
    results/joint/filtering/goats.masked.vcf.gz \
    -Oz \
    -o results/joint/filtering/goats.annotated.vcf.gz \
    -- -t AC,AN,MAF,F_MISSING
```

## 4. Filtra per missingness e minor allele count

Con 12 individui diploidi possiamo osservare fino a 24 copie alleliche per sito. Richiediamo:

- `F_MISSING<=0.10`: al massimo un individuo con genotipo mancante (1/12 = 8,33%).
- `AC>=2`: almeno due copie dell'allele ALT.
- `(AN-AC)>=2`: almeno due copie dell'allele REF.

Le ultime due condizioni equivalgono a MAC ≥ 2 per SNP biallelici. Rimuovono siti monomorfici e singleton (alleli osservati una sola volta).

```bash
# Filter sites by missingness and minor allele count
bcftools view \
    -i 'F_MISSING<=0.10 && AC>=2 && (AN-AC)>=2' \
    -Oz \
    -o results/joint/filtering/goats.filtered.vcf.gz \
    results/joint/filtering/goats.annotated.vcf.gz

bcftools index -t results/joint/filtering/goats.filtered.vcf.gz
```

## 5. Controlla il dataset filtrato

Confrontiamo il numero di record nelle diverse fasi del filtraggio.

```bash
# Count variants at each filtering step
for VCF in \
    results/joint/goats.joint.vcf.gz \
    results/joint/filtering/goats.snps.vcf.gz \
    results/joint/filtering/goats.filtered.vcf.gz
do
    echo "$(basename "$VCF"): $(bcftools index -n "$VCF")"
done
```

```text
goats.joint.vcf.gz: 40419
goats.snps.vcf.gz: 32375
goats.filtered.vcf.gz: 9565
```

```bash
# Generate variant and per-sample statistics
bcftools stats -s - \
    results/joint/filtering/goats.filtered.vcf.gz \
    > results/joint/filtering/goats.filtered.stats.txt

grep '^SN' results/joint/filtering/goats.filtered.stats.txt
```

```text
SN      0       number of samples:      12
SN      0       number of records:      9565
SN      0       number of no-ALTs:      0
SN      0       number of SNPs: 9565
SN      0       number of MNPs: 0
SN      0       number of indels:       0
SN      0       number of others:       0
SN      0       number of multiallelic sites:   0
SN      0       number of multiallelic SNP sites:       0
```

```bash
# Inspect per-sample counts
grep '^# PSC' results/joint/filtering/goats.filtered.stats.txt
grep '^PSC' results/joint/filtering/goats.filtered.stats.txt
```

<details>
<summary>Output del collaudo</summary>

```text
# PSC, Per-sample counts. Note that the ref/het/hom counts include only SNPs, for indels see PSI. The rest include both SNPs and indels.
# PSC   [2]id   [3]sample       [4]nRefHom      [5]nNonRefHom   [6]nHets        [7]nTransitions [8]nTransversions       [9]nIndels      [10]average depth       [11]nSingletons [12]nHapRef     [13]nHapAlt     [14]nMissing
PSC     0       IRCA-F2-5026    5215    1276    3044    3048    1272    0       15.7    25      0       0       30
PSC     0       IRCA-F2-5064    4841    1269    3136    3103    1302    0       11.0    27      0       0       319
PSC     0       IRCA-F3-0597    4811    1012    3241    2993    1260    0       9.9     8       0       0       501
PSC     0       IRCA-F3-0600    4804    1160    3008    2943    1225    0       9.8     3       0       0       593
PSC     0       IRCA-I11-0001   4789    1198    2992    2985    1205    0       9.7     17      0       0       586
PSC     0       IRCA-I11-0002   4578    1163    2689    2713    1139    0       8.9     20      0       0       1135
PSC     0       IRCA-I11-0003   4264    1034    2869    2776    1127    0       8.1     3       0       0       1398
PSC     0       IRCA-I6-5237    5525    1186    2831    2841    1176    0       16.8    104     0       0       23
PSC     0       IRCA-K12-0005   4950    1114    3017    2924    1207    0       9.9     1       0       0       484
PSC     0       IRCA-K7-0009    5015    961     3567    3202    1326    0       15.9    35      0       0       22
PSC     0       IRCA-M12-0008   5464    1081    2989    2874    1196    0       14.9    57      0       0       31
PSC     0       IRCA-M7-0652    5024    842     3243    2912    1173    0       10.0    7       0       0       456
```

</details>

Per `IRCA-F2-5026` osserviamo 5.215 omozigoti reference, 1.276 omozigoti alternativi, 3.044 eterozigoti e 30 genotipi mancanti. Il totale è 9.565 SNP. La missingness individuale è 30/9.565 ≈ 0,31%.

`IRCA-I11-0002` e `IRCA-I11-0003` hanno rispettivamente 11,87% e 14,62% di genotipi mancanti. Il filtro del punto 4 riguarda i siti, non gli individui: è quindi possibile che la missingness individuale superi il 10%. Manteniamo tutti gli individui e, nel prossimo modulo, selezioneremo soltanto SNP con genotipi completi.

La proporzione di eterozigoti tra gli SNP selezionati non equivale all'eterozigosità genomica: non include i siti invarianti e dipende dai filtri applicati.

---

[← Modulo precedente](../11_joint_variant_calling/README.it.md) | [Indice dei tutorial](../README.it.md) | [Modulo successivo →](../13_population_genetics/README.it.md)
