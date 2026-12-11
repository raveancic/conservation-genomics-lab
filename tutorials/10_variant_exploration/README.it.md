# 10 — Esplorazione e statistiche del VCF

[English](README.md) | **Italiano**

[← Indice dei tutorial](../README.it.md)

Nel modulo precedente abbiamo generato un VCF compresso contenente le varianti candidate del campione `IRCA-F2-5026`. Utilizziamo [BCFtools](https://samtools.github.io/bcftools/bcftools.html) per esplorarne la struttura, interpretare i genotipi e riassumere le varianti.

## 1. Indicizzazione del VCF e verifica del campione

Come per il BAM, un indice permette di accedere direttamente a intervalli genomici senza decomprimere e leggere tutto il file. Il VCF prodotto nel modulo 09 è compresso in formato BGZF; `-t` genera l'indice Tabix (`.tbi`).

```bash
# Create a Tabix index
bcftools index -t results/variants/${SAMPLE}.vcf.gz

# Count variant records using the index
bcftools index -n results/variants/${SAMPLE}.vcf.gz

# List sample names
bcftools query -l results/variants/${SAMPLE}.vcf.gz
```

```text
14269
IRCA-F2-5026
```

| Comando | Descrizione |
| --- | --- |
| `index -t` | Genera l'indice Tabix |
| `index -n` | Conta i record tramite l'indice |
| `query -l` | Elenca i nomi dei campioni |

Il VCF contiene 14.269 record e un solo campione, identificato dal campo `SM` del read group nel BAM. Il numero di record non corrisponde necessariamente al numero di alleli alternativi.

Se si rigenera il VCF, occorre rigenerarne anche l'indice (usando `index -f -t` per sovrascrivere un indice già esistente).

## 2. Struttura del VCF

Il Variant Call Format (VCF) è un formato testuale tabulato. Le righe che iniziano con `##` descrivono i metadati, mentre `#CHROM` identifica le colonne. Le righe successive contengono i record delle varianti.

```bash
# Inspect the VCF header
bcftools view -h results/variants/${SAMPLE}.vcf.gz

# Inspect the first ten variant records
bcftools view -H results/variants/${SAMPLE}.vcf.gz | head
```

<details>
<summary>Output completo — Header del VCF</summary>

```text
##fileformat=VCFv4.2
##FILTER=<ID=PASS,Description="All filters passed">
##bcftoolsVersion=1.25+htslib-1.25
##bcftoolsCommand=mpileup -Ou -f data/reference/goat.lab.fasta -R data/metadata/goats/targets.core.lab.bed -q 20 -Q 20 -a FORMAT/DP,FORMAT/AD results/alignment/IRCA-F2-5026.marked.bam
##reference=file://data/reference/goat.lab.fasta
##contig=<ID=chr1_region2,length=102000>
##contig=<ID=chr2_region1,length=102000>
##contig=<ID=chr3_region1,length=102000>
##contig=<ID=chr3_region2,length=102000>
##contig=<ID=chr4_region1,length=102000>
##contig=<ID=chr4_region2,length=102000>
##contig=<ID=chr5_region1,length=102000>
##contig=<ID=chr5_region2,length=102000>
##contig=<ID=chr6_region1,length=102000>
##contig=<ID=chr6_region2,length=102000>
##contig=<ID=chr7_region2,length=102000>
##contig=<ID=chr8_region1,length=102000>
##contig=<ID=chr8_region2,length=102000>
##contig=<ID=chr9_region2,length=102000>
##contig=<ID=chr10_region1,length=102000>
##contig=<ID=chr10_region2,length=102000>
##contig=<ID=chr11_region1,length=102000>
##contig=<ID=chr11_region2,length=102000>
##contig=<ID=chr12_region1,length=102000>
##contig=<ID=chr13_region1,length=102000>
##contig=<ID=chr13_region2,length=102000>
##contig=<ID=chr14_region1,length=102000>
##contig=<ID=chr14_region2,length=102000>
##contig=<ID=chr16_region1,length=102000>
##contig=<ID=chr16_region2,length=102000>
##contig=<ID=chr17_region1,length=102000>
##contig=<ID=chr19_region1,length=102000>
##contig=<ID=chr19_region2,length=102000>
##contig=<ID=chr20_region1,length=102000>
##contig=<ID=chr22_region1,length=102000>
##contig=<ID=chr22_region2,length=102000>
##contig=<ID=chr24_region2,length=102000>
##contig=<ID=chr25_region1,length=102000>
##contig=<ID=chr25_region2,length=102000>
##contig=<ID=chr26_region1,length=102000>
##contig=<ID=chr26_region2,length=102000>
##contig=<ID=chr27_region1,length=102000>
##contig=<ID=chr28_region1,length=102000>
##contig=<ID=chr28_region2,length=102000>
##ALT=<ID=*,Description="Represents allele(s) other than observed.">
##INFO=<ID=INDEL,Number=0,Type=Flag,Description="Indicates that the variant is an INDEL.">
##INFO=<ID=IDV,Number=1,Type=Integer,Description="Maximum number of raw reads supporting an indel">
##INFO=<ID=IMF,Number=1,Type=Float,Description="Maximum fraction of raw reads supporting an indel">
##INFO=<ID=DP,Number=1,Type=Integer,Description="Raw read depth">
##INFO=<ID=VDB,Number=1,Type=Float,Description="Variant Distance Bias for filtering splice-site artefacts in RNA-seq data (bigger is better)",Version="3">
##INFO=<ID=RPBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Read Position Bias (closer to 0 is better)">
##INFO=<ID=MQBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Mapping Quality Bias (closer to 0 is better)">
##INFO=<ID=BQBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Base Quality Bias (closer to 0 is better)">
##INFO=<ID=MQSBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Mapping Quality vs Strand Bias (closer to 0 is better)">
##INFO=<ID=SCBZ,Number=1,Type=Float,Description="Mann-Whitney U-z test of Soft-Clip Length Bias (closer to 0 is better)">
##INFO=<ID=SGB,Number=1,Type=Float,Description="Segregation based metric, http://samtools.github.io/bcftools/rd-SegBias.pdf">
##INFO=<ID=MQ0F,Number=1,Type=Float,Description="Fraction of MQ0 reads (smaller is better)">
##FORMAT=<ID=PL,Number=G,Type=Integer,Description="List of Phred-scaled genotype likelihoods">
##FORMAT=<ID=DP,Number=1,Type=Integer,Description="Number of high-quality bases">
##FORMAT=<ID=AD,Number=R,Type=Integer,Description="Allelic depths (high-quality bases)">
##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">
##INFO=<ID=AC,Number=A,Type=Integer,Description="Allele count in genotypes for each ALT allele, in the same order as listed">
##INFO=<ID=AN,Number=1,Type=Integer,Description="Total number of alleles in called genotypes">
##INFO=<ID=DP4,Number=4,Type=Integer,Description="Number of high-quality ref-forward , ref-reverse, alt-forward and alt-reverse bases">
##INFO=<ID=MQ,Number=1,Type=Float,Description="Average mapping quality">
##bcftools_callVersion=1.25+htslib-1.25
##bcftools_callCommand=call -mv -Oz -o results/variants/IRCA-F2-5026.vcf.gz; Date=Fri Dec 11 11:48:53 2026
##bcftools_viewVersion=1.25+htslib-1.25
##bcftools_viewCommand=view -h results/variants/IRCA-F2-5026.vcf.gz; Date=Fri Dec 11 12:32:29 2026
#CHROM	POS	ID	REF	ALT	QUAL	FILTER	INFO	FORMAT	IRCA-F2-5026
```

</details>

<details>
<summary>Output — Primi dieci record del VCF</summary>

```text
chr1_region2	2684	.	G	T	90.1412	.	DP=13;VDB=0.74324;SGB=-0.590765;RPBZ=-1.61024;MQBZ=0;MQSBZ=0;BQBZ=-0.294392;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=1,7,2,3;MQ=60	GT:PL:DP:AD	0/1:123,0,167:13:8,5
chr1_region2	2779	.	C	T	126.352	.	DP=15;VDB=0.96193;SGB=-0.636426;RPBZ=0.752901;MQBZ=0;MQSBZ=0;BQBZ=-1.71681;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,3,2,5;MQ=60	GT:PL:DP:AD	0/1:159,0,202:15:8,7
chr1_region2	2933	.	CCTGGAAGGCTG	CCTG	138.806	.	INDEL;IDV=4;IMF=0.266667;DP=15;VDB=0.628447;SGB=-0.556411;RPBZ=-1.50276;MQBZ=0.603023;MQSBZ=0;BQBZ=-1.71681;SCBZ=-0.603023;MQ0F=0;AC=1;AN=2;DP4=8,2,3,1;MQ=59.3571	GT:PL:DP:AD	0/1:172,0,255:14:10,4
chr1_region2	3512	.	T	C	121.295	.	DP=14;VDB=0.275478;SGB=-0.616816;RPBZ=1.67829;MQBZ=0;MQSBZ=0;BQBZ=-0.197147;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,3,3,3;MQ=60	GT:PL:DP:AD	0/1:154,0,202:14:8,6
chr1_region2	3608	.	G	A	94.4045	.	DP=10;VDB=0.819532;SGB=-0.590765;RPBZ=-0.31334;MQBZ=0;MQSBZ=0;BQBZ=0.632456;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,3,2,3;MQ=60	GT:PL:DP:AD	0/1:127,0,124:10:5,5
chr1_region2	3654	.	T	C	155.306	.	DP=11;VDB=0.770293;SGB=-0.651104;RPBZ=-1.32983;MQBZ=0;MQSBZ=0;BQBZ=-0.20553;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=1,2,3,5;MQ=60	GT:PL:DP:AD	0/1:189,0,64:11:3,8
chr1_region2	3745	.	A	G	157.323	.	DP=14;VDB=0.526163;SGB=-0.651104;RPBZ=0.194076;MQBZ=0;MQSBZ=0;BQBZ=-0.523345;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,4,5,3;MQ=60	GT:PL:DP:AD	0/1:190,0,147:14:6,8
chr1_region2	4407	.	G	A	104.182	.	DP=16;VDB=0.622148;SGB=-0.616816;RPBZ=-0.976187;MQBZ=0;MQSBZ=0;BQBZ=1.32216;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=5,5,1,5;MQ=60	GT:PL:DP:AD	0/1:137,0,221:16:10,6
chr1_region2	4542	.	C	A	180.164	.	DP=17;VDB=0.894468;SGB=-0.670168;RPBZ=-0.380188;MQBZ=0;MQSBZ=0;BQBZ=-0.276289;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=3,3,4,6;MQ=60	GT:PL:DP:AD	0/1:213,0,140:16:6,10
chr1_region2	4804	.	G	A	102.305	.	DP=7;VDB=0.444886;SGB=-0.590765;RPBZ=-0.774597;MQBZ=0;MQSBZ=0;BQBZ=0.390803;SCBZ=0;MQ0F=0;AC=1;AN=2;DP4=2,0,3,2;MQ=60	GT:PL:DP:AD	0/1:136,0,40:7:2,5
```

</details>

L'header riporta la versione del formato (VCFv4.2), la versione di BCFtools (1.25), la reference, i 39 segmenti da 102.000 bp, i comandi e le definizioni delle annotazioni. Le ultime due righe `bcftools_view...` sono aggiunte durante la visualizzazione dell'header.

| Campo | Descrizione |
| --- | --- |
| `CHROM` | Sequenza della reference |
| `POS` | Posizione locale, 1-based |
| `ID` | Identificativo della variante, se disponibile |
| `REF` | Allele della reference |
| `ALT` | Uno o più alleli alternativi |
| `QUAL` | Qualità della chiamata a livello di sito, in scala Phred |
| `FILTER` | Stato del filtraggio del record |
| `INFO` | Annotazioni relative al sito |
| `FORMAT` | Ordine e significato dei campi per campione |
| `IRCA-F2-5026` | Valori dei campi FORMAT per il nostro individuo |

Il simbolo `.` in `ID` indica un identificativo non assegnato; in `FILTER` indica che non è stato applicato un filtraggio del record. Non equivale a `PASS`. La presenza di una definizione di `PASS` nell'header non significa che le varianti abbiano superato un filtro.

## 3. Estrazione e interpretazione dei genotipi

Con `bcftools query` possiamo selezionare soltanto i campi che ci interessano. Le parentesi quadre indicano i campi da estrarre per ciascun campione; `\t` separa le colonne e `\n` termina il record.

```bash
# Extract alleles, genotypes and allelic depths
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT\t%DP\t%AD]\n' \
    results/variants/${SAMPLE}.vcf.gz | head
```

<details>
<summary>Output — Genotipi e profondità alleliche dei primi dieci record</summary>

```text
chr1_region2	2684	G	T	0/1	13	8,5
chr1_region2	2779	C	T	0/1	15	8,7
chr1_region2	2933	CCTGGAAGGCTG	CCTG	0/1	14	10,4
chr1_region2	3512	T	C	0/1	14	8,6
chr1_region2	3608	G	A	0/1	10	5,5
chr1_region2	3654	T	C	0/1	11	3,8
chr1_region2	3745	A	G	0/1	14	6,8
chr1_region2	4407	G	A	0/1	16	10,6
chr1_region2	4542	C	A	0/1	16	6,10
chr1_region2	4804	G	A	0/1	7	2,5
```

</details>

| Campo | Descrizione |
| --- | --- |
| `GT` | Genotipo inferito |
| `PL` | Verosimiglianze dei genotipi in scala Phred, normalizzate |
| `DP` | Profondità per campione: basi di alta qualità secondo BCFtools |
| `AD` | Profondità per REF e per ciascun ALT, nello stesso ordine degli alleli |

### Codifica del genotipo (GT)

`0` indica l'allele REF; `1` il primo ALT; `2` il secondo ALT, e così via.

| GT | Interpretazione |
| --- | --- |
| `0/0` | Omozigote reference |
| `0/1` | Eterozigote REF/ALT1 |
| `1/1` | Omozigote ALT1 |
| `1/2` | Eterozigote per due alleli alternativi |
| `./.` | Genotipo diploide mancante |

Il separatore `/` indica che il genotipo non è fasato; `|` indica un genotipo fasato. La codifica non identifica automaticamente l'origine materna o paterna dell'allele. REF non significa necessariamente ancestrale e ALT non significa necessariamente derivato.

### Esempio 1 — SNP eterozigote

Il primo record del nostro VCF contiene:

```text
CHROM: chr1_region2
POS:   2684
REF:   G
ALT:   T
QUAL:  90.1412
FORMAT: GT:PL:DP:AD
SAMPLE: 0/1:123,0,167:13:8,5
```

| Campo | Valore | Interpretazione |
| --- | --- | --- |
| GT | `0/1` | Genotipo G/T |
| PL | `123,0,167` | G/G, G/T, T/T rispettivamente |
| DP | 13 | Profondità per campione |
| AD | `8,5` | 8 osservazioni a supporto di G, 5 a supporto di T |

Per un sito diploide biallelico, i PL sono riportati nell'ordine `0/0`, `0/1`, `1/1`. Il valore minimo (0) identifica il genotipo con la verosimiglianza massima; non è una probabilità di errore pari a zero.

Il genotipo G/T è quello maggiormente supportato dai dati in questo esempio. I PL derivano dalle verosimiglianze dei genotipi e non sono probabilità posteriori; QUAL descrive invece la confidenza nella presenza della variante, non la qualità del singolo genotipo.

La frazione delle osservazioni a supporto dell'allele alternativo è:

```text
5 / (8 + 5) = 0.3846 (38.46%)
```

Un eterozigote non deve necessariamente avere esattamente il 50% di osservazioni per allele. Campionamento casuale delle molecole, profondità e bias di allineamento possono influenzare il bilanciamento allelico. Il caller usa anche le qualità delle evidenze, non solo il rapporto AD.

### Esempio 2 — Delezione eterozigote

Il terzo record del VCF riporta:

```text
CHROM: chr1_region2
POS:   2933
REF:   CCTGGAAGGCTG
ALT:   CCTG
FORMAT: GT:PL:DP:AD
SAMPLE: 0/1:172,0,255:14:10,4
```

Le sequenze REF e ALT hanno rispettivamente 12 e 4 basi. L'allele alternativo rappresenta una delezione di 8 bp rispetto alla reference:

```text
REF  CCTG GAAGGCTG
ALT  CCTG --------
```

Questa è una rappresentazione schematica degli alleli del record, non un nuovo allineamento delle reads. Il genotipo `0/1` indica che l'individuo possiede entrambi gli alleli; AD riporta 10 osservazioni a supporto di REF e 4 a supporto di ALT.

Nel record `INFO/DP=15`, mentre `FORMAT/DP=14`. Il primo riporta la profondità grezza del sito secondo BCFtools, il secondo la profondità di alta qualità del campione. Questi valori, e la somma di AD, non devono necessariamente coincidere. Anche la profondità media del modulo 08 è una misura differente.

### Annotazioni del sito (INFO)

| Campo | Interpretazione |
| --- | --- |
| `AC` | Numero di copie di ciascun ALT nei genotipi chiamati |
| `AN` | Numero totale di alleli chiamati |
| `DP4` | Evidenze REF-forward, REF-reverse, ALT-forward, ALT-reverse |
| `MQ` | Mapping quality media riportata dal caller |
| `INDEL` | Flag che identifica una variante indel |
| `RPBZ`, `MQBZ`, `BQBZ` | Statistiche di bias di posizione, mapping quality e base quality |

Per lo SNP a 2684, `AC=1;AN=2` indica una copia di T su due alleli chiamati; `DP4=1,7,2,3` corrisponde a 8 osservazioni REF e 5 ALT, distribuite sui due orientamenti. AC/AN non è AD/DP: il primo rapporto deriva dai genotipi, il secondo dalle osservazioni di sequenziamento.

## 4. Statistiche delle varianti

```bash
# Generate variant statistics
bcftools stats results/variants/${SAMPLE}.vcf.gz \
    > results/variants/${SAMPLE}.stats.txt

# Display summary numbers
grep '^SN' results/variants/${SAMPLE}.stats.txt
```

```text
SN	0	number of samples:	1
SN	0	number of records:	14269
SN	0	number of no-ALTs:	0
SN	0	number of SNPs:	12765
SN	0	number of MNPs:	0
SN	0	number of indels:	1504
SN	0	number of others:	0
SN	0	number of multiallelic sites:	115
SN	0	number of multiallelic SNP sites:	9
```

| Categoria | Numero |
| --- | ---: |
| Record totali | 14.269 |
| Record SNP | 12.765 |
| Record indel | 1.504 |
| Record MNP | 0 |
| Siti multiallelici | 115 |
| Siti SNP multiallelici | 9 |

In questo VCF, i conteggi SNP e indel sommano al numero di record. Le categorie di `bcftools stats` non sono necessariamente disgiunte in un VCF generico: i conteggi multiallelici, ad esempio, non vanno sommati ai record totali. Un sito multiallelico contiene più di un ALT.

I primi dieci record sono tutti eterozigoti, ma non rappresentano necessariamente il resto del VCF. Il numero totale di varianti non è una misura diretta dell'eterozigosità individuale: servono il numero di genotipi eterozigoti e un denominatore di siti valutabili, inclusi quelli invarianti, con criteri di qualità coerenti.

Il VCF è costituito da chiamate candidate, non da un dataset sottoposto a filtraggio finale. Un sito assente dal VCF di sole varianti non può essere interpretato automaticamente come `0/0`. Per confrontare più individui è preferibile un joint variant calling, seguito da filtri e controlli appropriati.

## 5. Salvataggio dei risultati

```bash
# Locate the final files
ll results/variants/${SAMPLE}.vcf.gz*
ll results/variants/${SAMPLE}.stats.txt
ll results/alignment/${SAMPLE}.coverage.tsv
```

| File | Contenuto |
| --- | --- |
| `${SAMPLE}.vcf.gz` | VCF compresso |
| `${SAMPLE}.vcf.gz.tbi` | Indice Tabix |
| `${SAMPLE}.stats.txt` | Statistiche delle varianti |
| `${SAMPLE}.coverage.tsv` | Statistiche di copertura dal modulo 08 |

Nell'Explorer di VS Code, fai clic destro sui file e seleziona **Download**. Conserva insieme VCF e indice; se necessario, salva anche il BAM finale con il suo indice e i report QC.

Ferma il server Python con `Ctrl+C` nel terminale in cui è in esecuzione. Ferma il Codespace a fine lavoro per interrompere il consumo di risorse di calcolo. Eliminalo soltanto dopo aver verificato di aver salvato i risultati necessari.

Con questo modulo si conclude il percorso dalle reads FASTQ alle varianti genomiche di un individuo di *Capra aegagrus*. Le regioni target sono una selezione del genoma, non il genoma completo; non sono state ancora eseguite analisi di popolazione.

Riferimenti: [BCFtools manual](https://samtools.github.io/bcftools/bcftools.html) · [VCF v4.2 specification](https://samtools.github.io/hts-specs/VCFv4.2.pdf).

---

[← 09 — Variant calling](../09_variant_calling/README.it.md) | [Indice dei tutorial](../README.it.md)
