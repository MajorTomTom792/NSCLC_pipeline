#writefile NSCLC_Snakefile.smk
configfile: "config_data/yml/module_config.yml"

import pandas as pd
import numpy as np
import os
from pathlib import Path

### Extracts input GEO name from the module_config.yml
GEO_name = config['Ascession_geo_name']
accessions_file = f"config_data/data/{GEO_name}/SRR_Acc_List.txt"

### Opens the initial accessions file download in /config_data/data
with open(accessions_file) as f:
    ACCESSIONS = [line.strip() for line in f if line.strip()]


### Regula Ultima, only once everything is done can this snakefile be laid to rest
rule Regula_Ultima:
    input:
        ### Depends on the output of the last snakerule
        expand("results/FastQC/{GEO_name}/{accession}_fastqc.html", GEO_name=GEO_name, accession=ACCESSIONS)

### Downloads fastq.gz from ENA, faster than from NCBI
rule download_ena:
    output: 
        fq = "config_data/data/{GEO_name}/{accession}.fastq.gz"
    shell:
        """
        url=$(curl -s "https://ebi.ac.uk{wildcards.accession}&result=read_run&fields=fastq_ftp" | tail -n +2 | cut -f 2)
        curl -fL "https://$url" -o {output.fq}
        """

### FastQC analysis of download ENA data
rule QC_analysis:
    input:
        expand("config_data/data/{GEO_name}/{accession}.fastq.gz", GEO_name=GEO_name, accession=ACCESSIONS)
    output:
        html = expand("results/FastQC/{GEO_name}/{accession}_fastqc.html", GEO_name=GEO_name, accession=ACCESSIONS),
        zip  = expand("results/FastQC/{GEO_name}/{accession}_fastqc.zip", GEO_name=GEO_name, accession=ACCESSIONS)
    params:
        threads = config['fastqc_params']['threads'],
        outdir = 'results/FastQC/{GEO_name}/'
    shell:
        '''
        mkdir -p "results/FastQC/{GEO_name}/"
        fastqc -t {threads} -o {outdir} {input}
        '''


