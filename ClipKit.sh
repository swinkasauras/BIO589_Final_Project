#!/bin/bash
#SBATCH --job-name=clipkit 
#SBATCH --output=clipkit_%j.out
#SBATCH --error=clipkit_%j.err
#SBATCH --nodes=1		
#SBATCH --ntasks-per-node=1	
#SBATCH --cpus-per-task=10
#SBATCH --mem=10G
#SBATCH --time=02:00:00
#SBATCH --partition=x
#SBATCH --mail-type=END, FAIL 
#SBATCH --mail-user=email

module load python3/3.13.1 #clipkit requires python 3.9 or higher
module load parallel
export PATH=$HOME/.local/bin:$PATH

ALN=path to aligned loci
TRIM=path to output directory for trimmed loci
mkdir -p $TRIM

#run clipkit using the default settings
parallel -j $SLURM_CPUS_PER_TASK \
  "clipkit {} -o $TRIM/{/.}.trim.fasta" ::: $ALN/*.aln.fasta
