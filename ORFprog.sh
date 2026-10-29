#!/bin/bash
rm ffn.txt faa.txt

fn="100226.110.2"

# This calls from another file that will translate the sequence into an amino acid 
source ./translationKEY.sh

# Find ORFs
# 1. Groups the nucl. in groups of 3, e.g. ATG CGG ...; then looks for a stop codon (taa, tag or tga) and breaks into a new line.
# 3. Looks for the first ATG, keeping the ATG in the sequence; then in the next line, removes the empty space.
# 4. grep -E (use extended regular expression), here looks at the beginning of the sequence for the ATG and looks for a stop codon and keeps it.
find_orfs() {
sed -E 's/.../& /g ; s/taa|tag|tga/&\n/g' | 
  sed 's/atg/\n&/ ; s/^ //' |
  grep -E '^atg.*(tag|taa|tga)'
}

# This will clean up the input and put it into a large forward string. 
# 1. Selects the test at the first header and ending at the next header, this will check for multiple headers and not just one. 
# 2. grep will remove '>' and only leaving the sequence. 
# 3. tr will remove the next line and join them into one line.
sed -n '/^>/,/^>/p' "$fn" |
  grep -v '^>' |
  tr -d '\n' > fs.txt #forward strand

# Reverse Strand
tr 'atgc' 'tacg' < fs.txt | rev > rs.txt

# Forward Strand
# 1. Choose a 'frame', F+1, F+2, F+3
# 2. Shift the sequence to the frame, frame 1 starts at character 1, frame 2 starts at character 2, frame 3 starts at character 3
# 3. Does the find_orfs function
# 4. grep -n adds a line number to each ORF; e.g. 1:atg...
# 5. sed -E (allows to use extended regular expression) makes a header for each ORF (e.g. >F1+1_ORF 1). 
#    ^ matches the start at the beginning of the line with
#    ([0-9]+) captures the ORF number, such as 1
#    : matches the colon added by grep -n 
#    (.*) captures the rest of the line - the nucleotides sequence 
#    ${frame} is replaced by the current frame number 
#    \1 inserts the captured ORF number
#    \n adds a newline
#    \2 inserts  the captured sequence
# 6. save and counts the results: tee -a append, it adds the current frame’s output to the end of ffn while also passing them to the next command. grep -c counts the headers for the current frame. Without tee -a, it the file would replace the file's contents each time it runs
for frame in 1 2 3; do
  count=$(cut -c "${frame}-" fs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR+${frame}_ORF \1\n\2/" |
    tee -a ffn.txt |
    grep -c "^>FR+${frame}_ORF")

  echo "F+$frame ORFs: $count"
done

# Reverse frames
for frRev in 1 2 3; do
  count=$(cut -c "${frRev}-" rs.txt |
    find_orfs |
    grep -n '^' |
    sed -E "s/^([0-9]+):(.*)/>FR-${frRev}_ORF \1\n\2/" |
    tee -a ffn.txt |
    grep -c "^>FR-${frRev}_ORF")

  echo "F-$frRev ORFs: $count"
done

# Translate, then remove spaces from sequence lines in both files
traslation ffn.txt > faa.txt
sed -i '/^>/!s/[[:blank:]]//g' ffn.txt faa.txt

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
