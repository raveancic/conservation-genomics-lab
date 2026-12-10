# 10 — Esplorazione e statistiche del VCF

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Esplorare record di varianti, genotipi ed evidenze di profondità allelica; salvare i risultati.

**Software:** [BCFtools](https://www.htslib.org/)

Esegui i comandi dalla radice del progetto, nel terminale principale, salvo diversa indicazione.

## Azione 1 — Indicizza il VCF e verifica il campione

**Perché?** Un indice tabix (`.tbi`) permette l’accesso diretto al VCF compresso. Verifica numero di record e nome del campione derivato dal read group del BAM.

```bash
bcftools index -t results/variants/${SAMPLE}.vcf.gz
bcftools index -n results/variants/${SAMPLE}.vcf.gz
bcftools query -l results/variants/${SAMPLE}.vcf.gz
```

**Risultato atteso:** Test: 14.269 record; campione `IRCA-F2-5026`.

## Azione 2 — Esplora la struttura del VCF

**Perché?** L’header definisce segmenti della reference e campi di annotazione. CHROM e POS identificano la posizione (a partire da 1); REF e ALT descrivono gli alleli; QUAL è la qualità della variante; FILTER lo stato del filtraggio; INFO contiene annotazioni del sito; FORMAT descrive i campi per campione.

```bash
bcftools view -h results/variants/${SAMPLE}.vcf.gz
bcftools view -H results/variants/${SAMPLE}.vcf.gz | head
```

## Azione 3 — Estrai le evidenze dei genotipi

**Perché?** GT codifica il genotipo (0 = REF, 1 = primo ALT, 2 = secondo ALT, ecc.; slash = non fasato). DP è la profondità del campione usata dal caller e AD contiene le profondità per REF e ciascun ALT in ordine. Gli alleli mancanti sono indicati da un punto.

```bash
bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT[\t%GT\t%DP\t%AD]\n' \
    results/variants/${SAMPLE}.vcf.gz | head
```

**Risultato atteso:** Per un sito biallelico diploide, 0/1 è eterozigote e 1/1 omozigote alternativo. 0/0 è omozigote reference, sebbene tali siti invarianti siano generalmente assenti da questo VCF individuale di sole varianti.

## Azione 4 — Riassumi le varianti

**Perché?** Calcola numero e tipologia dei record di varianti. Esamina i valori riassuntivi (SN).

```bash
bcftools stats results/variants/${SAMPLE}.vcf.gz \
    > results/variants/${SAMPLE}.stats.txt
grep '^SN' results/variants/${SAMPLE}.stats.txt
```

**Risultato atteso:** Test: 14.269 record totali; 12.765 record SNP; 1.504 record indel; 115 siti multiallelici (di cui 9 SNP multiallelici). Sono varianti candidate, non un dataset filtrato definitivo.

## Azione 5 — Salva il lavoro

**Perché?** Nell’Explorer di VS Code fai clic destro sui file desiderati e seleziona Download. Salva il VCF con il suo indice, le statistiche delle varianti e la tabella di copertura. Ferma il server Python con Ctrl+C nel suo terminale. Ferma il Codespace a fine lavoro per non continuare a consumare risorse di calcolo; eliminalo solo dopo aver salvato i file necessari.

## Note e interpretazione

Domande: quali varianti sono eterozigoti? Come AD supporta il genotipo? Perché il conteggio delle varianti del VCF non è una misura diretta dell’eterozigosità? La reference comprende segmenti selezionati, non il genoma completo, e non sono stati collaudati il filtraggio finale o le inferenze di popolazione.

---

[← Modulo precedente](../09_variant_calling/README.it.md) | [Indice dei tutorial](../README.it.md)
