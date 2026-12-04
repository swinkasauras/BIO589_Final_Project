#Before running ASTRAL, we need to use the bootstrapped trees from IQ-TREE to help us estimate node support for the species tree

Navigate to your output directory where all the IQ-TREE output files ended up and run in the command line:

1. cat *.treefile >> gene_trees.tre
#creates a .tre file with all the generated gene trees, one tree per line

2. ls *.ufboot > astral_boot.txt
#creates a file with all the files containing bootstrapped trees

3. D=/path_to_iqtree_output_files 
#creates a shell variable with the path to where the IQ-TREE output files are stored

4. sed "s#^#$D/#" $D/astral_boot.txt > $D/astral_boot_abs.txt 
#adds the path in step 3 to the beginning of every line in astral_boot.txt

5. while read -r f; do [ -s "$f" ] || echo "MISSING: $f"; done < $D/astral_boot_abs.txt | head 
#checks that every listed boostrap file exists, and prints MISSING if any file is missing or 0 bytes

#Now we can create our SLURM job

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

#run astral
astral \
-i /path_to/gene_trees.tre \
-b /path_to/astral_boot_abs.txt \ #multi-locus bootstrapping with 100 replicates
-o /output_file_path/astral.tre #use the path to designate where you want your output file to end up

