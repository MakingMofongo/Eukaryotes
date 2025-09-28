#!/bin/bash

# Download WGS data for selected deep-sea taxonomy IDs
# Based on intelligent filtering from the complete NCBI taxonomy database

set -e  # Exit on any error

echo "=== Downloading WGS Data for Selected Deep-Sea Taxa ==="
echo "Using intelligently filtered taxonomy IDs from 1.8M eukaryotic taxa"
echo

# Create directories
mkdir -p selected_wgs_data
mkdir -p logs

# Log file
LOG_FILE="logs/selected_wgs_download_$(date +%Y%m%d_%H%M%S).log"
exec 1> >(tee -a "$LOG_FILE")
exec 2> >(tee -a "$LOG_FILE" >&2)

echo "Starting selected WGS download at $(date)"
echo "Log file: $LOG_FILE"
echo

# Path to taxid2wgs.pl script
TAXID_SCRIPT="/home/rasheed/Downloads/taxid2wgs.pl"

if [ ! -f "$TAXID_SCRIPT" ]; then
    echo "ERROR: taxid2wgs.pl not found at $TAXID_SCRIPT"
    exit 1
fi

echo "1. Processing priority deep-sea taxonomy IDs..."
echo "=============================================="

# Read priority taxonomy IDs (skip header lines)
priority_file="taxonomy_data/priority_deep_sea_taxids.txt"

if [ ! -f "$priority_file" ]; then
    echo "ERROR: Priority taxonomy file not found: $priority_file"
    echo "Please run filter_deep_sea_taxa.py first"
    exit 1
fi

# Count total IDs to process
total_ids=$(grep -v '^#' "$priority_file" | grep -v '^$' | wc -l)
echo "Found $total_ids priority taxonomy IDs to process"
echo

processed=0
successful=0
total_projects=0

# Process each taxonomy ID
while IFS=$'\t' read -r taxid name rank; do
    # Skip comments and empty lines
    [[ "$taxid" =~ ^#.*$ ]] && continue
    [[ -z "$taxid" ]] && continue
    
    processed=$((processed + 1))
    echo "[$processed/$total_ids] Processing: $name (taxid: $taxid, rank: $rank)"
    
    # Clean name for filename (remove special characters)
    clean_name=$(echo "$name" | sed 's/[^a-zA-Z0-9]/_/g' | sed 's/__*/_/g' | sed 's/^_\|_$//g')
    alias_file="selected_wgs_data/${clean_name}_${taxid}_wgs"
    
    echo "  Running: perl $TAXID_SCRIPT -title \"$name WGS\" -alias_file $alias_file $taxid"
    
    # Run taxid2wgs.pl with timeout to avoid hanging
    if timeout 60 perl "$TAXID_SCRIPT" -title "$name WGS" -alias_file "$alias_file" "$taxid"; then
        if [ -f "${alias_file}.nvl" ]; then
            project_count=$(wc -l < "${alias_file}.nvl" 2>/dev/null || echo "0")
            if [ "$project_count" -gt 0 ]; then
                echo "  ✓ SUCCESS: Found $project_count WGS projects"
                successful=$((successful + 1))
                total_projects=$((total_projects + project_count))
                
                # Show sample projects
                if [ "$project_count" -le 3 ]; then
                    echo "    Projects:"
                    grep "^VDBLIST" "${alias_file}.nvl" | head -1 | cut -d' ' -f2- | tr ' ' '\n' | head -3 | sed 's/^/      /'
                else
                    echo "    Sample projects:"
                    grep "^VDBLIST" "${alias_file}.nvl" | head -1 | cut -d' ' -f2- | tr ' ' '\n' | head -3 | sed 's/^/      /'
                    echo "      ... and $((project_count - 3)) more"
                fi
            else
                echo "  ⚠ No WGS projects found for this taxid"
                rm -f "${alias_file}.nvl"  # Clean up empty file
            fi
        else
            echo "  ⚠ No alias file created - likely no WGS data available"
        fi
    else
        echo "  ✗ FAILED: Timeout or error processing taxid $taxid"
    fi
    
    echo
    
    # Small delay to be nice to NCBI servers
    sleep 1
    
done < <(grep -v '^#' "$priority_file" | grep -v '^$')

echo
echo "2. Processing additional high-priority taxa..."
echo "============================================="

# Process some high-priority taxa as well
high_priority_file="taxonomy_data/high_priority_taxids.txt"
additional_processed=0
additional_limit=10  # Limit additional processing

if [ -f "$high_priority_file" ]; then
    echo "Processing up to $additional_limit additional high-priority taxa..."
    
    while IFS=$'\t' read -r taxid name rank keywords && [ $additional_processed -lt $additional_limit ]; do
        # Skip comments, empty lines, and taxa we already processed
        [[ "$taxid" =~ ^#.*$ ]] && continue
        [[ -z "$taxid" ]] && continue
        
        # Check if we already processed this taxid
        if grep -q "^$taxid" "$priority_file" 2>/dev/null; then
            continue
        fi
        
        additional_processed=$((additional_processed + 1))
        processed=$((processed + 1))
        
        echo "[$additional_processed/$additional_limit] Processing additional: $name (taxid: $taxid)"
        
        clean_name=$(echo "$name" | sed 's/[^a-zA-Z0-9]/_/g' | sed 's/__*/_/g' | sed 's/^_\|_$//g')
        alias_file="selected_wgs_data/${clean_name}_${taxid}_wgs"
        
        if timeout 60 perl "$TAXID_SCRIPT" -title "$name WGS" -alias_file "$alias_file" "$taxid"; then
            if [ -f "${alias_file}.nvl" ]; then
                project_count=$(wc -l < "${alias_file}.nvl" 2>/dev/null || echo "0")
                if [ "$project_count" -gt 0 ]; then
                    echo "  ✓ SUCCESS: Found $project_count WGS projects"
                    successful=$((successful + 1))
                    total_projects=$((total_projects + project_count))
                else
                    echo "  ⚠ No WGS projects found"
                    rm -f "${alias_file}.nvl"
                fi
            else
                echo "  ⚠ No alias file created"
            fi
        else
            echo "  ✗ FAILED: Error processing taxid $taxid"
        fi
        
        sleep 1
        
    done < <(grep -v '^#' "$high_priority_file" | grep -v '^$')
fi

echo
echo "3. Creating summary and usage instructions..."
echo "============================================"

# Create comprehensive summary
cat > selected_wgs_data/download_summary.txt << EOF
Deep-Sea eDNA WGS Download Summary
=================================
Download Date: $(date)
Total taxonomy IDs processed: $processed
Successful downloads: $successful
Total WGS projects found: $total_projects

Success rate: $(( successful * 100 / processed ))%

Available WGS alias files:
EOF

# List all created alias files
find selected_wgs_data -name "*.nvl" -exec basename {} .nvl \; | sort >> selected_wgs_data/download_summary.txt

# Create usage script
cat > selected_wgs_data/search_selected_wgs.sh << 'EOF'
#!/bin/bash
# Script to search your eDNA sequences against the selected deep-sea WGS archives

# Setup BLAST environment
source ../setup_blast_env.sh

echo "Available WGS databases:"
ls -1 *.nvl | sed 's/.nvl$//' | nl

echo
echo "Usage examples:"
echo

echo "1. Search against a specific database:"
echo "   blastn_vdb -query your_sequences.fasta -db database_name -outfmt 7 -out results.txt"
echo

echo "2. Search against all databases:"
echo "   for db in *.nvl; do"
echo "     db_name=\${db%.nvl}"
echo "     blastn_vdb -query your_sequences.fasta -db \$db_name -outfmt 7 -out results_\${db_name}.txt"
echo "   done"
echo

echo "3. High-confidence search (strict e-value):"
echo "   blastn_vdb -query your_sequences.fasta -db database_name -evalue 1e-20 -outfmt 7 -out strict_results.txt"
EOF

chmod +x selected_wgs_data/search_selected_wgs.sh

echo "✓ Created usage script: selected_wgs_data/search_selected_wgs.sh"

echo
echo "4. Final Summary:"
echo "================="
echo "✅ Processed $processed carefully selected deep-sea taxonomy IDs"
echo "✅ Successfully found WGS data for $successful taxa"
echo "✅ Total WGS projects available: $total_projects"
echo "✅ Success rate: $(( successful * 100 / processed ))%"

echo
echo "Files created in selected_wgs_data/:"
ls -la selected_wgs_data/

echo
echo "🎯 READY FOR DEEP-SEA eDNA ANALYSIS!"
echo
echo "Next steps:"
echo "1. cd selected_wgs_data"
echo "2. ./search_selected_wgs.sh  # See usage examples"
echo "3. Run BLAST searches against your selected WGS archives"
echo "4. Analyze results for novel deep-sea taxa discovery"

if [ $successful -gt 0 ]; then
    echo
    echo "🔬 Your AI/ML pipeline now has access to:"
    echo "   - $successful taxonomically-targeted WGS archives"
    echo "   - $total_projects individual WGS projects"
    echo "   - Focused on deep-sea and marine eukaryotes"
    echo "   - Optimized for discovering novel taxa"
else
    echo
    echo "⚠️  No WGS data found for the selected taxa."
    echo "   This could mean:"
    echo "   - The selected taxa don't have WGS projects yet"
    echo "   - Network connectivity issues"
    echo "   - Try expanding to more taxonomy categories"
fi

echo
echo "=== Selected WGS download completed at $(date) ==="
echo "Log saved to: $LOG_FILE"
