#!/bin/bash
#SBATCH --job-name=astral
#SBATCH --output=astral_%j.out
#SBATCH --error=astral_%j.err
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=100G
#SBATCH --cpus-per-task=10
#SBATCH --time=24:00:00
#SBATCH --partition=x
#SBATCH --mail-user=email   
#SBATCH --mail-type=END,FAIL

module load astral

##run astral with multi-locus bootstrapping with 100 replicates

astral \
-i /path_to/gene_trees.tre \
-b /path_to/astral_boot_abs.txt \ 
-o /output_file_path/astral.tre #use the path to designate where you want your output file to end up

