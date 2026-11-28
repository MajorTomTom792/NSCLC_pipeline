#writefile NSCLC_Snakefile.smk
configfile: "config_data/yml/module_config.yml"

import pandas as pd
import numpy as np
import os
from pathlib import Path

GEO_name = config['Ascession_geo_name']
accessions_file = f"config_data/data/{GEO_name}/SRR_Acc_List.txt"

with open(accessions_file) as f:
    ACCESSIONS = [line.strip() for line in f if line.strip()]

rule sra_download_file:
    input:
        expand("config_data/data/{GEO_name}/{accession}.fastq.gz", GEO_name=GEO_name, accession=ACCESSIONS)

rule download_ena:
    output:
        fq = "config_data/data/{GEO_name}/{accession}.fastq.gz"
    shell:
        """
        url=$(curl -s "https://ebi.ac.uk{wildcards.accession}&result=read_run&fields=fastq_ftp" | tail -n +2 | cut -f 2)
        curl -fL "https://$url" -o {output.fq}
        """










#rule extract_assecssion:
#    input:
#        ascessions
#    output:
#        dir_fasterq = "config:data/data/"
#    shell:
#        """
#       fasterq-dump {wildcards.ASCESSION} -O config_data/data/{}
#        """

#rule QC_analysis:
#    input:
#        expand("{gz_samples_path}", gz_samples_path=configfile['gz_files'])
#    output:
#        "/fastqc/outputTabs"
#    shell:
#        """
#        mkdir 
#        fastqc -t {input_samples.loc[Num_samples]} -outdir {output}
#        """
#        '''