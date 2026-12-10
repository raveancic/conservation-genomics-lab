# 04 — Quality control with FastQC

**English** | [Italiano](README.it.md)

[Tutorial index](../README.md)

**Objective:** Evaluate sequencing quality before processing reads.

**Software:** [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) · [Python](https://www.python.org/)

Run commands from the project root in the main terminal unless otherwise stated.

## Action 1 — Run FastQC

**Why?** FastQC evaluates base quality, GC content, sequence length, adapter content and other properties. Use `--outdir`: the installed version does not accept `-o`.

```bash
time fastqc \
    -t "$THREADS" \
    --outdir results/qc/raw \
    "$R1" "$R2"
ll results/qc/raw/
```

**Expected result:** Two HTML reports and two ZIP archives. The pilot took about 9.5 seconds.

## Action 2 — Open the reports in the browser

**Why?** Open a **second** terminal from the project root and run a local HTTP server. Keep it running and return to the original analysis terminal for subsequent commands.

```bash
python -m http.server 8000 \
    --bind 127.0.0.1 \
    --directory results/qc
```

**Expected result:** In the Codespaces **PORTS** tab, open port 8000 in the browser (globe icon); keep visibility **Private**. Open `raw/` and an `_fastqc.html` file. If the port does not appear, use Add Port / Forward a Port and enter 8000.

## Action 3 — Interpret the report

**Why?** Inspect Per base sequence quality, Per sequence quality scores, Per sequence GC content, Sequence length distribution and Adapter content. A warning is a diagnostic signal, not automatically a reason to discard the data.

## Notes and interpretation

Questions: Is quality lower at the ends of the reads? Are adapters detectable? Do R1 and R2 differ? These ENA reads appear to have been preprocessed, so a modest trimming effect is expected. The Python server was tested in Codespaces; embedded Live Preview was unreliable in the pilot.

---

[← Previous module](../03_fastq_exploration/README.md) | [Tutorial index](../README.md) | [Next module →](../05_read_trimming/README.md)
