# Tutorial del laboratorio

[English](README.md) | **Italiano**

[← README del progetto](../README.it.md)

## Dalle reads alle varianti genomiche

Segui i moduli nell’ordine indicato. Copia soltanto i comandi nei blocchi Bash, non gli output attesi. Lavora dalla radice del progetto e conserva lo stesso terminale principale; se lo riapri, ripristina le variabili del modulo 02.

FASTQ → FastQC → fastp → MultiQC → BWA → SAMtools → BCFtools → VCF

## Indice

1. [00 — Accesso a GitHub Codespaces](00_getting_started/README.it.md)
2. [01 — Linux e il terminale Bash](01_linux_and_bash/README.it.md)
3. [02 — Download dei dati e del genoma di riferimento](02_data_download/README.it.md)
4. [03 — Esplorazione dei file FASTQ](03_fastq_exploration/README.it.md)
5. [04 — Controllo di qualità con FastQC](04_quality_control/README.it.md)
6. [05 — Trimming e confronto della qualità](05_read_trimming/README.it.md)
7. [06 — Allineamento delle reads con BWA](06_read_alignment/README.it.md)
8. [07 — Processamento BAM: ordinamento, mate e duplicati](07_bam_processing/README.it.md)
9. [08 — Statistiche di allineamento e copertura](08_alignment_statistics/README.it.md)
10. [09 — Variant calling con BCFtools](09_variant_calling/README.it.md)
11. [10 — Esplorazione e statistiche del VCF](10_variant_exploration/README.it.md)

## Dataset e stato del collaudo

[Dataset v1.0](https://github.com/raveancic/conservation-genomics-lab/releases/tag/dataset-v1.0) — 12 individui; il percorso manuale analizza IRCA-F2-5026. Il workflow fino al VCF è stato eseguito in Codespaces il 10 dicembre 2026. Alcuni comandi esplorativi sono inclusi come supporto; i risultati numerici sono quelli del test, non soglie universali. Joint calling e PCA non sono inclusi, perché non ancora collaudati.

[Documentazione tecnica di preparazione](../docs/dataset_preparation.md)
