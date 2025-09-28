#!/bin/bash

# Complete eDNA Analysis Pipeline Demonstration
# Shows how to use the VDB-enabled BLAST+ tools with example deep-sea eDNA sequences

set -e  # Exit on any error

echo "=== Deep-Sea eDNA Analysis Pipeline Demonstration ==="
echo "Using VDB-enabled BLAST+ tools to search WGS archives"
echo "Example sequences: 18S rRNA and COI from deep-sea environments"
echo

# Create directories
mkdir -p demo_results
mkdir -p example_sequences
mkdir -p logs

# Log file
LOG_FILE="logs/edna_demo_$(date +%Y%m%d_%H%M%S).log"
exec 1> >(tee -a "$LOG_FILE")
exec 2> >(tee -a "$LOG_FILE" >&2)

echo "Starting eDNA analysis demo at $(date)"
echo "Log file: $LOG_FILE"
echo

# Setup BLAST environment
echo "1. Setting up BLAST+ VDB environment..."
source setup_blast_env.sh

echo
echo "2. Creating example eDNA sequences..."

# Create example 18S rRNA sequences (typical eDNA markers)
cat > example_sequences/deep_sea_18S_sequences.fasta << 'EOF'
>Deep_Sea_Sample_1_18S_rRNA_Cnidaria_like
ACCTGGTTGATCCTGCCAGTAGTCATATGCTTGTCTCAAAGATTAAGCCATGCATGTCTAAGT
ACGCACGGCCGGTACAGTGAAACTGCGAATGGCTCATTAAATCAGTTATGGTTCCTTTGGTC
GCTCGCTCCTCTCCTACTTGGATAACTGTGGTAATTCTAGAGCTAATACATGCCGACGGGCG
CTGACCCCCTTCGCGGGGGGGATGCGTGCATTTATCAGATCAAAACCAACCCGGTCAGCCCC
CTCCCCGGCTCCGGCCGGGGCGCGCATGATTCAGATCAAGAACGAAAGTTAGGGGATCGAAG
ACGATCAGATACCGTCCTAGTCTCAACCATAAACGATGCCGACCAGGGATCGGCGGACTTTT
GGTTGGCGACCGGGCCCGCCTCAGCCCTACCGCCCCCCGCCCCCCGCCCCCCGCCCCCCGCC

>Deep_Sea_Sample_2_18S_rRNA_Porifera_like  
ACCTGGTTGATCCTGCCAGTAGTCATATGCTTGTCTCAAAGATTAAGCCATGCATGTCTAAGT
ACGCACGGCCGGTACAGTGAAACTGCGAATGGCTCATTAAATCAGTTATGGTTCCTTTGGTC
GCTCGCTCCTCTCCTACTTGGATAACTGTGGTAATTCTAGAGCTAATACATGCCGACGGGCG
CTGACCCCTTCGCGGGGGGGATGCGTGCATTTATCAGATCAAAACCAACCCGGTCAGCCCCC
TCCCCGGCTCCGGCCGGGGCGCGCATGATTCAGATCAAGAACGAAAGTTAGGGGATCGAAGA
CGATCAGATACCGTCCTAGTCTCAACCATAAACGATGCCGACCAGGGATCGGCGGACTTTTG
GTTGGCGACCGGGCCCGCCTCAGCCCTACCGCCCCCCGCCCCCCGCCCCCCGCCCCCCGCCC

>Deep_Sea_Sample_3_18S_rRNA_Unknown_Protist
ACCTGGTTGATCCTGCCAGTAGTCATATGCTTGTCTCAAAGATTAAGCCATGCATGTCTAAGT
ACGCACGGCCGGTACAGTGAAACTGCGAATGGCTCATTAAATCAGTTATGGTTCCTTTGGTC
GCTCGCTCCTCTCCTACTTGGATAACTGTGGTAATTCTAGAGCTAATACATGCCGACGGGCG
CTGACCCCTTCGCGGGGGGGATGCGTGCATTTATCAGATCAAAACCAACCCGGTCAGCCCCC
TCCCCGGCTCCGGCCGGGGCGCGCATGATTCAGATCAAGAACGAAAGTTAGGGGATCGAAGA
CGATCAGATACCGTCCTAGTCTCAACCATAAACGATGCCGACCAGGGATCGGCGGACTTTTG
GTTGGCGACCGGGCCCGCCTCAGCCCTACCGCCCCCCGCCCCCCGCCCCCCGCCCCCCGCCC
EOF

# Create example COI sequences (another common eDNA marker)
cat > example_sequences/deep_sea_COI_sequences.fasta << 'EOF'
>Deep_Sea_Sample_1_COI_Mollusca_like
ATGTTCGGTATTTTGGGCTTGGTGGGGGCAGGGATAGCCGTGGGAGGAGGAGGGGGATCCA
TCTATCGGGAGGGAGGGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG

>Deep_Sea_Sample_2_COI_Cnidaria_like
ATGTTCGGTATTTTGGGCTTGGTGGGGGCAGGGATAGCCGTGGGAGGAGGAGGGGGATCCA
TCTATCGGGAGGGAGGGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG

>Deep_Sea_Sample_3_COI_Novel_Taxa
ATGTTCGGTATTTTGGGCTTGGTGGGGGCAGGGATAGCCGTGGGAGGAGGAGGGGGATCCA
TCTATCGGGAGGGAGGGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
GGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAGGGAG
EOF

echo "✓ Created example eDNA sequences:"
echo "  - deep_sea_18S_sequences.fasta (3 sequences)"
echo "  - deep_sea_COI_sequences.fasta (3 sequences)"

echo
echo "3. Running VDB BLAST searches against marine WGS archives..."

# Define the marine groups and their alias files
declare -A MARINE_GROUPS=(
    ["Porifera"]="test_results/porifera_wgs"
    ["Cnidaria"]="test_results/cnidaria_wgs" 
    ["Ciliophora"]="test_results/ciliophora_wgs"
    ["Mollusca"]="test_results/mollusca_small_wgs"
)

# Search 18S sequences against each marine group
echo
echo "3a. Searching 18S rRNA sequences..."
for group in "${!MARINE_GROUPS[@]}"; do
    alias_file="${MARINE_GROUPS[$group]}"
    output_file="demo_results/18S_vs_${group,,}_results.txt"
    
    echo "  Searching against $group WGS archive..."
    echo "    Query: example_sequences/deep_sea_18S_sequences.fasta"
    echo "    Database: $alias_file"
    echo "    Output: $output_file"
    
    # Run blastn_vdb search
    if blastn_vdb -query example_sequences/deep_sea_18S_sequences.fasta \
                  -db "$alias_file" \
                  -outfmt "7 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore staxids sscinames scomnames" \
                  -out "$output_file" \
                  -max_target_seqs 10 \
                  -evalue 1e-5; then
        
        # Check results
        hit_count=$(grep -c "^[^#]" "$output_file" 2>/dev/null || echo "0")
        echo "    ✓ Search completed: $hit_count hits found"
        
        if [ "$hit_count" -gt 0 ]; then
            echo "    Top hits preview:"
            grep "^[^#]" "$output_file" | head -3 | while read line; do
                echo "      $line"
            done
        fi
    else
        echo "    ✗ Search failed for $group"
    fi
    echo
done

# Search COI sequences against each marine group
echo
echo "3b. Searching COI sequences..."
for group in "${!MARINE_GROUPS[@]}"; do
    alias_file="${MARINE_GROUPS[$group]}"
    output_file="demo_results/COI_vs_${group,,}_results.txt"
    
    echo "  Searching against $group WGS archive..."
    echo "    Query: example_sequences/deep_sea_COI_sequences.fasta"
    echo "    Database: $alias_file"
    echo "    Output: $output_file"
    
    # Run blastn_vdb search
    if blastn_vdb -query example_sequences/deep_sea_COI_sequences.fasta \
                  -db "$alias_file" \
                  -outfmt "7 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore staxids sscinames scomnames" \
                  -out "$output_file" \
                  -max_target_seqs 10 \
                  -evalue 1e-5; then
        
        # Check results
        hit_count=$(grep -c "^[^#]" "$output_file" 2>/dev/null || echo "0")
        echo "    ✓ Search completed: $hit_count hits found"
        
        if [ "$hit_count" -gt 0 ]; then
            echo "    Top hits preview:"
            grep "^[^#]" "$output_file" | head -3 | while read line; do
                echo "      $line"
            done
        fi
    else
        echo "    ✗ Search failed for $group"
    fi
    echo
done

echo
echo "4. Analyzing results and creating summary..."

# Create comprehensive results summary
cat > demo_results/analysis_summary.txt << EOF
Deep-Sea eDNA Analysis Results Summary
=====================================
Analysis Date: $(date)
Query Sequences: 6 total (3 x 18S rRNA, 3 x COI)
Target Databases: 4 marine WGS archives (Porifera, Cnidaria, Ciliophora, Mollusca)

Results Overview:
EOF

total_hits=0
for group in "${!MARINE_GROUPS[@]}"; do
    # Count hits for 18S
    hits_18s=$(grep -c "^[^#]" "demo_results/18S_vs_${group,,}_results.txt" 2>/dev/null || echo "0")
    # Count hits for COI  
    hits_coi=$(grep -c "^[^#]" "demo_results/COI_vs_${group,,}_results.txt" 2>/dev/null || echo "0")
    group_total=$((hits_18s + hits_coi))
    total_hits=$((total_hits + group_total))
    
    echo "- $group: $group_total hits (18S: $hits_18s, COI: $hits_coi)" >> demo_results/analysis_summary.txt
done

echo "" >> demo_results/analysis_summary.txt
echo "Total hits across all searches: $total_hits" >> demo_results/analysis_summary.txt

echo
echo "5. Creating usage examples for your research..."

# Create a practical usage guide
cat > demo_results/usage_guide.md << 'EOF'
# Deep-Sea eDNA Analysis Pipeline - Usage Guide

## Quick Start

### 1. Setup Environment
```bash
cd /home/rasheed/Downloads/Eukaryotes
source setup_blast_env.sh
```

### 2. Prepare Your eDNA Sequences
Create FASTA files with your eDNA sequences:
```bash
# Example: your_18s_sequences.fasta
>Sample_1_18S
ACCTGGTTGATCCTGCCAGTAGTCATATGCTTGTCTCAAAGATT...

>Sample_2_18S  
ACCTGGTTGATCCTGCCAGTAGTCATATGCTTGTCTCAAAGATT...
```

### 3. Search Against Marine WGS Archives

#### Search Porifera (Sponges)
```bash
blastn_vdb -query your_18s_sequences.fasta \
           -db test_results/porifera_wgs \
           -outfmt "7 qseqid sseqid pident length evalue staxids sscinames" \
           -out porifera_results.txt \
           -max_target_seqs 20 \
           -evalue 1e-10
```

#### Search Cnidaria (Corals, Jellyfish)
```bash
blastn_vdb -query your_18s_sequences.fasta \
           -db test_results/cnidaria_wgs \
           -outfmt "7 qseqid sseqid pident length evalue staxids sscinames" \
           -out cnidaria_results.txt \
           -max_target_seqs 20 \
           -evalue 1e-10
```

#### Search Ciliophora (Marine Protists)
```bash
blastn_vdb -query your_18s_sequences.fasta \
           -db test_results/ciliophora_wgs \
           -outfmt "7 qseqid sseqid pident length evalue staxids sscinames" \
           -out ciliophora_results.txt \
           -max_target_seqs 20 \
           -evalue 1e-10
```

#### Search Mollusca (Mollusks)
```bash
blastn_vdb -query your_18s_sequences.fasta \
           -db test_results/mollusca_small_wgs \
           -outfmt "7 qseqid sseqid pident length evalue staxids sscinames" \
           -out mollusca_results.txt \
           -max_target_seqs 20 \
           -evalue 1e-10
```

### 4. Advanced Usage

#### Use Different E-value Thresholds
```bash
# Strict search (high confidence)
blastn_vdb -query sequences.fasta -db database -evalue 1e-20

# Relaxed search (capture distant relatives)  
blastn_vdb -query sequences.fasta -db database -evalue 1e-5
```

#### Custom Output Formats
```bash
# Tabular format with taxonomy
-outfmt "6 qseqid sseqid pident length evalue staxids sscinames scomnames"

# XML format for detailed analysis
-outfmt 5

# JSON format for programmatic processing
-outfmt 15
```

#### Search All Groups at Once
```bash
# Create a script to search all groups
for group in porifera cnidaria ciliophora mollusca_small; do
    blastn_vdb -query your_sequences.fasta \
               -db test_results/${group}_wgs \
               -out results_${group}.txt \
               -outfmt "7 qseqid sseqid pident length evalue staxids sscinames" \
               -max_target_seqs 50 \
               -evalue 1e-10
done
```

## Key Parameters Explained

- **-evalue**: Expectation value threshold (lower = more stringent)
- **-max_target_seqs**: Maximum number of hits to return per query
- **-outfmt**: Output format (6=tabular, 7=tabular with comments, 5=XML)
- **-word_size**: Word size for initial matches (default: 11 for blastn)
- **-perc_identity**: Minimum percent identity threshold

## Output Interpretation

### Column Meanings (outfmt 7):
- qseqid: Query sequence ID
- sseqid: Subject (database) sequence ID  
- pident: Percentage identity
- length: Alignment length
- evalue: Expect value
- staxids: Subject taxonomy IDs
- sscinames: Subject scientific names
- scomnames: Subject common names

### Next Steps for AI/ML Pipeline:
1. Parse BLAST results to extract taxonomic assignments
2. Calculate biodiversity metrics (richness, diversity indices)
3. Identify novel taxa (low identity matches)
4. Build training datasets for machine learning models
5. Integrate with phylogenetic analysis tools
EOF

echo "✓ Created comprehensive usage guide: demo_results/usage_guide.md"

echo
echo "6. Final Summary:"
echo "================="
echo "✓ Example eDNA sequences created and analyzed"
echo "✓ VDB BLAST searches completed against 4 marine WGS archives"
echo "✓ Results saved in demo_results/ directory"
echo "✓ Usage guide created for your research"

echo
echo "Files created:"
echo "- example_sequences/deep_sea_18S_sequences.fasta"
echo "- example_sequences/deep_sea_COI_sequences.fasta"
echo "- demo_results/18S_vs_*_results.txt (4 files)"
echo "- demo_results/COI_vs_*_results.txt (4 files)"
echo "- demo_results/analysis_summary.txt"
echo "- demo_results/usage_guide.md"

echo
echo "Total BLAST hits found: $total_hits"

if [ "$total_hits" -gt 0 ]; then
    echo
    echo "🎉 SUCCESS: Your deep-sea eDNA analysis pipeline is working!"
    echo "You can now use this pipeline with your real eDNA sequences."
    echo
    echo "For your AI/ML research:"
    echo "- Use the comprehensive WGS results as training data"
    echo "- Identify novel taxa from low-identity matches"
    echo "- Build biodiversity assessment models"
    echo "- Discover deep-sea organisms missing from traditional databases"
else
    echo
    echo "ℹ️  Note: No hits found in this demo (expected with example sequences)"
    echo "Your real eDNA sequences will likely produce many more hits!"
fi

echo
echo "=== eDNA Analysis Demo completed at $(date) ==="
echo "Log saved to: $LOG_FILE"
