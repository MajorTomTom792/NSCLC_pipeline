### Find isomiRs in GEO114711
### Compare awareness in GEO114711

import pandas as pd

configfile: "config/yml/isomiR_module.yml"

study_config = pd.read_csv(config["study_config"], sep="\t", index_col=0)
sample_config = pd.read_csv(config["sample_config"], sep="\t")

GEO_name = config["Ascession_geo_name"]
accessions_file = f"config/Accession_files/{GEO_name}/SRR_Acc_List.txt"

with open(accessions_file) as f:
    ACCESSIONS = [line.strip() for line in f if line.strip()]

adaptor = str(study_config.loc[GEO_name, "3_Adaptor"]).strip()
if not adaptor or adaptor.lower() in {"nan", "na"}:
    raise ValueError(f"No 3_Adaptor value for {GEO_name}")

wildcard_constraints:
    GEO_name=r"[^/]+",
    accession=r"SRR\d+"


rule Regula_Ultima:
    input:
        expand(
            "/Users/tyu28/FASTQ/Trimmed/{GEO_name}/{accession}_trimmed.fastq.gz",
            GEO_name=GEO_name,
            accession=ACCESSIONS,
        )


rule download_ena:
    output:
        raw_fq = "/Users/tyu28/FASTQ/{GEO_name}/{accession}_1.fastq.gz"
    shell:
        """
        mkdir -p "$(dirname "{output.raw_fq}")"
        url=$(curl -s "https://www.ebi.ac.uk/ena/portal/api/filereport?accession={wildcards.accession}&result=read_run&fields=fastq_ftp" | tail -n +2 | cut -f 2 | cut -d';' -f 1)
        if [ -z "$url" ]; then
            echo "No fastq_ftp URL returned for {wildcards.accession}" >&2
            exit 1
        fi
        curl -fL "https://$url" -o "{output.raw_fq}"
        """


rule cutadapt:
    input:
        fq="/Users/tyu28/FASTQ/{GEO_name}/{accession}_1.fastq.gz"

    output:
        fq="/Users/tyu28/FASTQ/Trimmed/{GEO_name}/{accession}_trimmed.fastq.gz"

    params:
        adapter=adaptor,
        threads=config["cutadapt_params"]["threads"],
        min_length=config["cutadapt_params"]["min_Length"],
        max_length=config["cutadapt_params"]["max_Length"]

    shell:
        """
        mkdir -p "/Users/tyu28/FASTQ/Trimmed/{wildcards.GEO_name}"
        cutadapt -j {params.threads} \
            -a {params.adapter} \
            -o "{output.fq}" "{input.fq}" \
            -m {params.min_length} \
            -M {params.max_length}
        """
