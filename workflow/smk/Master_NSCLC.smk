#writefile NSCLC_Snakefile.smk

### Find isomiRs in GEO114711
### Compare awareness in GEO114711



configfile: "config/yml/isomiR_module.yml"

import pandas as pd
import numpy as np
import os
from pathlib import Path

### How to iterate for each GEO study, or just iterate

### {wildcard.wildcard}
### Extracts the selected GEO study from the workflow config
GEO_name = config['Ascession_geo_name']
accessions_file = f"config/Accession_files/{GEO_name}/SRR_Acc_List.txt"

### Opens the accession list in config/Accession_files
with open(accessions_file) as f:
    ACCESSIONS = [line.strip() for line in f if line.strip()]

### Regula Ultima, only once everything is done can this snakefile be laid to rest
rule Regula_Ultima:
    input:
        ### Depends on the output of the last snakerule
        expand(
            "data/results/FastQC/{GEO_name}/{accession}_fastqc.html",
            GEO_name=GEO_name,
            accession=ACCESSIONS,
        )

### Downloads fastq.gz from ENA, faster than from NCBI
rule download_ena:
    output: 
        fq = "config/Accession_files/{GEO_name}/{accession}.fastq.gz"
    shell:
        """
        url=$(curl -s "https://ebi.ac.uk{wildcards.accession}&result=read_run&fields=fastq_ftp" | tail -n +2 | cut -f 2)
        curl -fL "https://$url" -o {output.fq}
        """

### FastQC analysis of download ENA data
rule QC_analysis:
    input:
        expand("config/Accession_files/{GEO_name}/{accession}.fastq.gz", GEO_name=GEO_name, accession=ACCESSIONS)
    output:
        html = expand("data/results/FastQC/{GEO_name}/{accession}_fastqc.html", GEO_name=GEO_name, accession=ACCESSIONS),
        zip  = expand("data/results/FastQC/{GEO_name}/{accession}_fastqc.zip", GEO_name=GEO_name, accession=ACCESSIONS)
    params:
        threads = config['fastqc_params']['threads'],
        outdir = f'data/results/FastQC/{GEO_name}/'
    shell:
        '''
        mkdir -p "{params.outdir}"
        fastqc -t {threads} -o {params.outdir} {input}
        '''

### add function that checks to create mkdir, with -p

rule multi_QC:
    input: 
        expand("data/results/FastQC/{GEO_name}/{accession}_fastqc.zip", GEO_name=GEO_name, accession=ACCESSIONS)
    output:
        "data/results/MultiQC/{GEO_name}/multiqc_report.html"
    wrapper: 
        "0.31.1/bio/multiqc"



'''
rule cutadapt:
    input:
        fq = "config/Accession_files/{GEO_name}/{accession}.fastq.gz"
    output:
        fq = "data/results/Cutadapt/{GEO_name}/{accession}_trimmed.fastq.gz"
    params:
        outdir = f"data/results/Cutadapt/{GEO_name}/",
        threads = config['cutadapt_params']['threads'],
        adapter = config['cutadapt_params']['adapter']
    shell:
'''
       # unzip -p SRR12879947_fastqc.zip "*/fastqc_data.txt" | awk '/^>>Overrepresented sequences/{flag=1; next} flag && !/^#/{print $1; exit}'
       # mkdir -p "{params.outdir}"
       # cutadapt -j {params.threads} -a {params.adapter} -o {output.fq} {input.fq} 
