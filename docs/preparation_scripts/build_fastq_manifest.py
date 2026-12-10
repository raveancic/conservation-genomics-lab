import csv
import re
from pathlib import Path

rows = []

with open("metadata/bam_read_groups.tsv") as handle:
    samples = list(csv.DictReader(handle, delimiter="\t"))

assert len(samples) == 12
assert len({s["sample"] for s in samples}) == 12
assert len({s["read_group"] for s in samples}) == 12

for sample in samples:
    name = sample["sample"]
    run = sample["read_group"]

    with open(f"metadata/ena/{run}.tsv") as handle:
        records = list(csv.DictReader(handle, delimiter="\t"))

    assert len(records) == 1, run

    record = records[0]

    assert record["run_accession"] == run
    assert record["library_layout"] == "PAIRED", run

    urls = record["fastq_ftp"].split(";")
    sizes = record["fastq_bytes"].split(";")
    checksums = record["fastq_md5"].split(";")

    assert len(urls) == len(sizes) == len(checksums) == 2, run

    mates = set()

    for url, size, md5 in zip(urls, sizes, checksums):
        filename = url.rsplit("/", 1)[-1]

        match = re.fullmatch(
            rf"{run}_([12])\.fastq\.gz", filename
        )

        assert match is not None, filename
        assert int(size) > 0
        assert re.fullmatch(r"[a-fA-F0-9]{32}", md5)

        mate = match.group(1)
        mates.add(mate)

        rows.append([
            name, run, mate, "http://" + url, size, md5
        ])

    assert mates == {"1", "2"}, run

assert len(rows) == 24

rows.sort(key=lambda row: (row[0], row[2]))

output = Path("metadata/selected_fastq.tsv")
temporary = output.with_suffix(".tsv.part")

with temporary.open("w") as handle:
    writer = csv.writer(
        handle, delimiter="\t", lineterminator="\n"
    )
    writer.writerow(["sample", "run", "mate", "url", "bytes", "md5"])
    writer.writerows(rows)

temporary.replace(output)

total = sum(int(row[4]) for row in rows)
remaining = sum(
    int(row[4]) for row in rows
    if row[1] != "ERR340344"
)

print(f"Samples: {len(samples)}")
print(f"FASTQ files: {len(rows)}")
print(f"Total size: {total / 1e9:.2f} GB")
print(f"Remaining download: {remaining / 1e9:.2f} GB")
