#writefile NSCLC_Snakefile.smk

### Find isomiRs in GEO114711
### Compare awareness in GEO114711

configfile: "config/yml/isomiR_module.yml"

import pandas as pd
import numpy as np
import os
from pathlib import Path

def outdir(wildcards, output):
    return os.path.dirname(output[0])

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
            "data/results/Cutadapt/{GEO_name}/{accession}_trimmed.fastq.gz",
            GEO_name=GEO_name,
            accession=ACCESSIONS,
        )
"""
### Downloads fastq.gz from ENA, faster than from NCBI
rule download_ena:
    output: 
        fq = "data/fastq_files/{GEO_name}/{accession}.fastq.gz"
    shell:
      
        # Run shell command to fetch url
        #url=$(curl -s "https://ebi.ac.uk{wildcards.accession}&result=read_run&fields=fastq_ftp" | tail -n +2 | cut -f 2)
        # actually downloads, using variable $url
        #curl -fL "https://$url" -o {output.fq}
   
   
"""
rule cutadapt:
    input:
        fq = "data/fastq_files/{GEO_name}/{accession}.fastq.gz"
    output:
        fq = "data/results/Cutadapt/{GEO_name}/{accession}_trimmed.fastq.gz"
    params:
        outdir = outdir(wildcards, output),
        threads = 2
        three_adapter = study_config['3_Adaptor']
        min_Length = 15
        max_Length = 30
    shell:
        """
        cutadapt -j {params.threads} -a {params.three_adapter} -o {output.fq} {input.fq} -m {params.min_Length} -M {params.max_Length}
        """

