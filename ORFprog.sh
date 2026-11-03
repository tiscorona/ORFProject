#!/bin/bash

fn="100226.110.2"
rm -f "${fn}.ffn" "${fn}.faa"

# This calls from another file that will translate the sequence into an amino acid 
source ./translationKEY.sh

# Find ORFs
find_orfs() {
sed -E 's/.../& /g ; s/taa|tag|tga/&\n/g' | 
  sed 's/atg/\n&/ ; s/^ //' |
  grep -E '^atg.*(tag|taa|tga)$'
}

# This will clean up the input and put it into a large forward string. 
sed -n '/^>/,/^>/p' "$fn" |
  grep -v '^>' |
  tr -d '\n' > fs.txt #forward strand

# Reverse Strand
tr 'atgc' 'tacg' < fs.txt | rev > rs.txt

fSum=0
rSum=0

for frame in 1 2 3; do
  #Forward Strand
  count=$(cut -c "${frame}-" fs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR+${frame}_ORF_\1\n\2/" |
    tee -a "${fn}.ffn" |
    grep -c "^>FR+${frame}_ORF")

  fSum=$((fSum + count))
  echo "F+$frame ORFs: $count"
  # Reverse Strand
  count=$(cut -c "${frame}-" rs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR-${frame}_ORF_\1\n\2/" |
    tee -a "${fn}.ffn" |
    grep -c "^>FR-${frame}_ORF")

  rSum=$((rSum + count))
  echo "F-$frame ORFs: $count"
  
  # Translate
  translation "${fn}.ffn" > "${fn}.faa"
  
done

echo -e "\nForward ORFs: $fSum\nReverse ORFs: $rSum\n"

# Clean the black spaces
sed -i '/^>/!s/[[:blank:]]//g' "${fn}.ffn" "${fn}.faa"

# just to clean the data
rm fs.txt rs.txt
echo "Successfully complete!"
echo ""
# This output helps check that I get the same count whenever I add something new. 
# output
# F+1 ORFs: 28
# F+2 ORFs: 40
# F+3 ORFs: 48
# F-1 ORFs: 37
# F-2 ORFs: 36
# F-3 ORFs: 32
