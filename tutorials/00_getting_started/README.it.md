# 00 — Accesso a GitHub Codespaces

[English](README.md) | **Italiano**

[Indice dei tutorial](../README.it.md)

**Obiettivo:** Creare un ambiente Linux indipendente, accessibile dal browser.

**Software:** [GitHub](https://github.com/) · [Codespaces](https://github.com/features/codespaces) · [Visual Studio Code](https://code.visualstudio.com/)

## Azione 1 — Crea il tuo ambiente

**Perché?** Accedi a un account GitHub gratuito (verifica la disponibilità della quota Codespaces). Apri il [repository del laboratorio](https://github.com/raveancic/conservation-genomics-lab), seleziona **Code → Codespaces → Create codespace on main** e scegli la macchina da 2 core, se richiesto. In alternativa usa [questo link](https://codespaces.new/raveancic/conservation-genomics-lab). Non occorrono fork o installazioni locali.

## Azione 2 — Apri il terminale e verifica l’ambiente

**Perché?** Nell’editor del browser apri Terminal → New Terminal. I software vengono installati automaticamente dal devcontainer. Verifica i comandi prima di iniziare.

```bash
pwd
nproc
for TOOL in fastqc multiqc fastp bwa samtools bcftools seqkit python Rscript; do
    command -v "$TOOL"
done
```

**Risultato atteso:** La directory di lavoro è `/workspaces/conservation-genomics-lab`; i programmi dovrebbero essere disponibili in `/opt/conda/bin/`.

## Note e interpretazione

Ogni studente ha un ambiente separato. Non occorre eseguire `git push`. Usa lo stesso terminale Bash principale per tutti i comandi di analisi. Se apri un nuovo terminale per le analisi, ripristina le variabili del modulo 02. Non copiare il prompt o gli output attesi nel terminale. Fermati se un comando restituisce un errore.

Il dataset contiene dati pubblici di sequenziamento di 12 capre selvatiche iraniane (*Capra aegagrus*), 24 FASTQ paired-end e 39 segmenti di reference (3.978.000 bp in totale). Fonte: ENA/NextGen; [Alberto et al., 2018, Nature Communications](https://doi.org/10.1038/s41467-018-03206-y). Analizzeremo manualmente un individuo. Le analisi di popolazione non fanno parte di questo tutorial collaudato.

---

[Indice dei tutorial](../README.it.md) | [Modulo successivo →](../01_linux_and_bash/README.it.md)
