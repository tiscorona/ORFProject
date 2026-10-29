#!/bin/bash

# sed -E allows to use extended regular expression, in this case it will find a 3 nucleotide and translates it to the accordingly amino acid.
traslation() {
  sed -E 's/ttt|ttc/F/g ;
    s/tta|ttg|ctt|ctc|cta|ctg/L/g;
    s/att|atc|ata/I/g;
    s/atg/M/g;
    s/gtt|gtc|gta|gtg/V/g;
    s/tct|tcc|tca|tcg/S/g;
    s/cct|ccc|cca|ccg/P/g;
    s/act|acc|aca|acg/T/g;
    s/gct|gcc|gca|gcg/A/g;
    s/tat|tac/Y/g;
    s/taa|tag|tga/*/g;
    s/cat|cac/H/g; 
    s/caa|cag/Q/g;
    s/aat|aac/N/g;
    s/aaa|aag/K/g;
    s/gat|gac/D/g;
    s/gaa|gag/E/g
    s/tgt|tgc/C/g;
    s/tgg/W/g;
    s/cgt|cgc|cga|cgg|aga|agg/R/g;
    s/agt|agc/S/g;
    s/ggt|ggc|gga|ggg/G/g' "$1"
}
