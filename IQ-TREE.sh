#Before starting the SLURM script, first we need to find out how many loci we have by running:

ls /directory_of_trimmed_loci/*aln.trim.fasta | wc -l

#Now we can create our SLURM script:

#!/bin/bash 
#SBATCH --job-name=iqtree
#SBATCH --output=iqtree_%j.out
#SBATCH --error=iqtree_%j.err
#SBATCH --nodes=1		
#SBATCH --ntasks-per-node=1	
#SBATCH --cpus-per-task=1	
#SBATCH --mem-per-cpu=10G
#SBATCH --time=24:00:00	
#SBATCH --partition=x
#SBATCH --mail-type=END,FAIL 
#SBATCH --mail-user=email	
#SBATCH --array=1-493%25 #adjust to number of loci found with ls

echo "I am job $SLURM_JOBID running on nodes $SLURM_JOB_NODELIST"

module load iqtree

OUT=path_to_output_for_iqtree
mkdir -p "$OUT"

# Make an array of fasta files
FILES=(/directory_of_trimmed_loci/*aln.trim.fasta)
FILE=${FILES[$SLURM_ARRAY_TASK_ID-1]}
b=$(basename "$FILE" .aln.trim.fasta)

echo "Processing file: $FILE"

# Run IQ-TREE
iqtree2 -s "$FILE" -bb 1000 -wbt -nm 2000 -ninit 250 -ntop 50 -T 1 --prefix "$OUT/$b" -redo -quiet
