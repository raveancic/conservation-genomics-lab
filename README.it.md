# Laboratorio di Genomica della Conservazione

[English](README.md) | **Italiano**

Laboratorio pratico di bioinformatica per gli studenti
universitari del corso di Genetica della Conservazione.

## Caso di studio: le capre selvatiche iraniane

Il laboratorio utilizza dati pubblici di sequenziamento
dell'intero genoma di 12 capre selvatiche iraniane
(*Capra aegagrus*).

## Come iniziare

1. Creare un account GitHub gratuito oppure accedere
   con il proprio account.
2. Aprire questo repository.
3. Selezionare Code > Codespaces.
4. Creare un Codespace sul branch main.
5. Aprire il terminale e seguire le istruzioni del laboratorio.

Tutti i software bioinformatici necessari sono già
predisposti nell'ambiente Codespaces.

[Avvia il laboratorio](https://codespaces.new/raveancic/conservation-genomics-lab)

## Obiettivi formativi

- Familiarizzare con Linux e la riga di comando.
- Comprendere i formati FASTQ, FASTA, SAM, BAM e VCF.
- Valutare la qualità del sequenziamento.
- Effettuare il trimming e l'allineamento delle reads.
- Identificare i duplicati.
- Stimare la profondità e la copertura di sequenziamento.
- Identificare le varianti genomiche.
- Esplorare la diversità genetica e la struttura di popolazione.

## Workflow bioinformatico

| Fase | Analisi | Software |
|---|---|---|
| 01 | Ambiente Linux ed esplorazione dei FASTQ | Bash |
| 02 | Controllo di qualità | FastQC |
| 03 | Trimming degli adattatori e delle basi di bassa qualità | fastp |
| 04 | Controllo di qualità dopo il trimming | FastQC / MultiQC |
| 05 | Allineamento delle reads | BWA |
| 06 | Processamento dei BAM | SAMtools |
| 07 | Identificazione dei duplicati | SAMtools |
| 08 | Profondità e copertura di sequenziamento | SAMtools |
| 09 | Identificazione delle varianti genomiche | BCFtools |
| 10 | Filtraggio delle varianti | BCFtools |
| 11 | Analisi delle componenti principali (PCA) | PLINK / R |

## Dataset

- Specie: *Capra aegagrus*
- Origine geografica: Iran
- Numero di individui: 12
- Tecnologia di sequenziamento: Illumina paired-end
- Fonte dei dati: ENA / NextGen
- Genoma di riferimento originale: CHIR1.0 (GCA_000317765.1)
- Reference ridotta: 39 regioni genomiche, circa 4 Mb
- Dimensione dei FASTQ compressi: circa 494 MB

Il dataset contiene reads reali e i relativi punteggi
di qualità depositati negli archivi pubblici.

Le reads sono state selezionate sulla base degli
allineamenti pubblicati e recuperate dai file FASTQ
disponibili su ENA, mantenendo anche i duplicati.

Il dataset è stato ridotto per consentire le analisi
in un ambiente GitHub Codespaces standard.

[Scarica il dataset didattico v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0)

## Pubblicazione scientifica di riferimento

Alberto et al. (2018).
Convergent genomic signatures of domestication
in sheep and goats.
Nature Communications 9, 813.

https://doi.org/10.1038/s41467-018-03206-y

## Struttura del repository

    .devcontainer/   Ambiente computazionale
    data/            Dati di input e metadati
    scripts/         Script di supporto
    tutorials/       Istruzioni del laboratorio
    docs/            Documentazione e preparazione dei dati
    results/         Risultati prodotti dagli studenti

## Limiti del dataset

I file FASTQ depositati sembrano essere stati sottoposti
a preprocessing prima della loro pubblicazione.

Il dataset ridotto è destinato a scopi didattici e non
rappresenta un'analisi completa dell'intero genoma.

Non sono state introdotte reads sintetiche, adattatori
artificiali o modifiche ai genotipi.

## Istruzioni del laboratorio

Segui le istruzioni dettagliate del laboratorio:

- [Tutorial in italiano](tutorials/README.it.md)
- [Tutorial in inglese](tutorials/README.md)
