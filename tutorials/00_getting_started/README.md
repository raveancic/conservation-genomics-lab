# 00 — Getting started: GitHub Codespaces

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Create an independent Linux workspace in the browser.

**Software:** [GitHub](https://github.com/) · [Codespaces](https://github.com/features/codespaces) · [Visual Studio Code](https://code.visualstudio.com/)

## Action 1 — Create your workspace

**Why?** Sign in to a free GitHub account (check that you have Codespaces quota available). Open the [lab repository](https://github.com/raveancic/conservation-genomics-lab), select **Code → Codespaces → Create codespace on main**, and choose the 2-core machine if prompted. Alternatively use [this link](https://codespaces.new/raveancic/conservation-genomics-lab). No fork or local software installation is needed.

## Action 2 — Open the terminal and check the environment

**Why?** In the browser editor, open Terminal → New Terminal. The software is installed automatically by the devcontainer. Check the commands before starting.

```bash
pwd
nproc
for TOOL in fastqc multiqc fastp bwa samtools bcftools seqkit python Rscript; do
    command -v "$TOOL"
done
```

**Expected result:** The working directory is `/workspaces/conservation-genomics-lab`; the tools should be available under `/opt/conda/bin/`.

## Notes and interpretation

Each student has a separate workspace. No `git push` is needed. Use the same main Bash terminal for all analysis commands. If you open a new analysis terminal, restore the variables from module 02. Do not copy the shell prompt or expected output into the terminal. Stop if a command reports an error.

The dataset contains public sequencing data from 12 Iranian wild goats (*Capra aegagrus*), 24 paired-end FASTQ files and 39 reference segments (3,978,000 bp in total). Source: ENA/NextGen; [Alberto et al., 2018, Nature Communications](https://doi.org/10.1038/s41467-018-03206-y). We will analyse one individual manually. The population-level workflow is not part of this validated tutorial.

---

[Tutorial index](../README.md) | [Next module →](../01_linux_and_bash/README.md)
