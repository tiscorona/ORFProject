#!/bin/bash

fn="100226.110.2"

# Clear output files from an earlier run
rm -f "${fn}.ffn" "${fn}.faa"

# Find ORFs
find_orfs() {
  sed -E 's/.../& /g; s/taa|tag|tga/&\n/g' |
    sed 's/atg/\n&/; s/^ //' |
    grep -E '^atg.*(tag|taa|tga)$'
}

# Extract the first FASTA sequence into one unwrapped line
sed -n '/^>/,/^>/p' "$fn" |
  grep -v '^>' |
  tr -d '\n' > fs.txt

# Make the reverse-complement sequence
tr 'atgc' 'tacg' < fs.txt | rev > rs.txt

fSum=0
rSum=0

for frame in 1 2 3; do
  count=$(cut -c "${frame}-" fs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR+${frame}_ORF_\1\n\2/" |
    tee -a "${fn}.ffn" |
    grep -c "^>FR+${frame}_ORF")

  fSum=$((fSum + count))
  echo "F+$frame ORFs: $count"

  count=$(cut -c "${frame}-" rs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR-${frame}_ORF_\1\n\2/" |
    tee -a "${fn}.ffn" |
    grep -c "^>FR-${frame}_ORF")

  rSum=$((rSum + count))
  echo "F-$frame ORFs: $count"
  
  # Translate
  sed -E -f translation "${fn}.ffn" > "${fn}.faa"
  
done

echo -e "\nForward ORFs: $fSum\nReverse ORFs: $rSum\n"

sed -i '/^>/!s/[[:blank:]]//g' "${fn}.ffn" "${fn}.faa"

rm -f fs.txt rs.txt

echo "ffn file lines: $(wc -l < "${fn}.ffn")"
echo "faa file lines: $(wc -l < "${fn}.faa")"
echo "Successfully complete!"
