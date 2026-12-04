I created a .txt file with a list of the names of the files I wanted to include in the analysis 
-> namelist.txt

#Create a SLURM script for our MAFFT analysis

#!/bin/bash
#SBATCH --job-name=mafft
#SBATCH --output=mafft_%j.out
#SBATCH --error=mafft_%j.err
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=10
#SBATCH --mem=20G
#SBATCH --time=12:00:00
#SBATCH --partition=x
#SBATCH --mail-user=email
#SBATCH --mail-type=END,FAIL

module load mafft
module load parallel

ASM=/path_to_assemblies   
NAMES=/path/namelist.txt        
COMB=/path_to_compiled_files_from_txt/combined_files
ALN=/output_path_of_aligned_loci/aligned_files
MINSEQ=11 #adjust number to be 2/3 number of input samples

rm -rf "$COMB"
mkdir -p "$COMB" "$ALN/logs"

#I had to have help to create this code based on how my data was organized, typically if you use HybPiper to create the contigs you can just use 
`retrieve` from HybPiper's functions to get the contigs organized; however the data I recieved was organized in a particular way that made it difficult
to gather the loci that were similar from each sample

##### STEP 1: one supercontig per specimen per locus -> one FASTA per locus #####

##create output file recording loci with possible paralogs
FLAGS="$COMB/../possible_paralogs.tsv" #can change the name to create a new .tsv for different runs
: > "$FLAGS"

#move into assembly root directory
cd "$ASM" || exit 1

#loop over sample names from $NAMES
while read -r s; do
  [ -z "$s" ] && continue
  for d in "$s"/*/; do
    l=$(basename "$d")
    clean=${l//,/}
    f="${d}${l}_contigs.fasta"
    [ -s "$f" ] || continue
    awk -v s="$s" -v loc="$clean" -v minlen=$MINLEN -v flags="$FLAGS" '
      function consider(   L, sc) {
        L = length(seq)
        if (L < minlen) return #ignore contigs shorter than the minimum length threshold
        sc = L * cov
        if (sc > best) { second = best; best = sc; bseq = seq }
        else if (sc > second) { second = sc }
      }
      /^>/ {
        if (seq != "") consider()
        seq = ""; cov = 1
        if (match($0, /cov_[0-9.]+/)) cov = substr($0, RSTART+4, RLENGTH-4) + 0
        next
      }
      { seq = seq $0 }
      END {
        if (seq != "") consider()
        if (best > 0) {
          print ">" s "\n" bseq
          if (second / best >= 0.5) print s "\t" loc "\t" second/best >> flags
        }
      }' "$f" >> "$COMB/$clean.fasta"
  done
done < "$NAMES"

##### STEP 2: align with mafft #####
##the settings used for mafft "--localpair", "--maxiterate 1000" for high accuracy alignment, 
##"--adjustdirection" to orient reverse complement reads, "--thread 1" for 1 thread per job

export ALN MINSEQ

align_locus() {
  f=$1
  b=$(basename "$f" .fasta)
  n=$(grep -c ">" "$f")
  if [ "$n" -ge "$MINSEQ" ]; then
    mafft --localpair --maxiterate 1000 --adjustdirection --thread 1 "$f" 2> "$ALN/logs/$b.log" \
      | sed 's/^>_R_/>/' > "$ALN/$b.aln.fasta"
  else
    #record loci that have fewer sequences than MINSEQ
    echo "$b: only $n sequences, skipped" >> "$ALN/logs/skipped.txt"
  fi
}
export -f align_locus

parallel -j $SLURM_CPUS_PER_TASK --eta align_locus ::: "$COMB"/*.fasta

#summary
echo "Alignments: $(ls $ALN/*.aln.fasta | wc -l)"
echo "Skipped: $(wc -l < $ALN/logs/skipped.txt 2>/dev/null || echo 0)"
