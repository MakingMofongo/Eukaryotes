#!/bin/bash

# Test script for downloading WGS data using selected marine eukaryotic taxonomy IDs
# Focus on key deep-sea groups for initial testing

set -e  # Exit on any error

echo "=== Testing WGS Download Pipeline ==="
echo "Using selected marine eukaryotic taxonomy IDs for deep-sea eDNA analysis"
echo

# Create test directories
mkdir -p test_results
mkdir -p wgs_data
mkdir -p logs

# Log file
LOG_FILE="logs/wgs_test_$(date +%Y%m%d_%H%M%S).log"
exec 1> >(tee -a "$LOG_FILE")
exec 2> >(tee -a "$LOG_FILE" >&2)

echo "Starting WGS test at $(date)"
echo "Log file: $LOG_FILE"
echo

# Selected taxonomy IDs for testing (key deep-sea groups)
declare -A TEST_GROUPS=(
    ["Cnidaria"]="6073"           # Corals, jellyfish, sea anemones
    ["Porifera"]="6040"           # Sponges (very common in deep sea)
    ["Ciliophora"]="5878"         # Ciliated protists (marine microbes)
    ["Mollusca_small"]="6447"     # Mollusks (will limit to avoid huge dataset)
)

echo "Selected test groups:"
for group in "${!TEST_GROUPS[@]}"; do
    taxid="${TEST_GROUPS[$group]}"
    echo "  - $group (taxid: $taxid)"
done
echo

# Check if we have taxid2wgs.pl
TAXID_SCRIPT="/home/rasheed/Downloads/taxid2wgs.pl"
if [ ! -f "$TAXID_SCRIPT" ]; then
    echo "ERROR: taxid2wgs.pl not found at $TAXID_SCRIPT"
    exit 1
fi

echo "1. Testing taxid2wgs.pl script with selected groups..."

# Test each group
for group in "${!TEST_GROUPS[@]}"; do
    taxid="${TEST_GROUPS[$group]}"
    alias_file="test_results/${group,,}_wgs"
    
    echo
    echo "Processing $group (taxid: $taxid)..."
    
    # Run taxid2wgs.pl to get WGS projects for this taxid
    echo "  Running: perl $TAXID_SCRIPT -title \"${group} WGS\" -alias_file $alias_file $taxid"
    
    if perl "$TAXID_SCRIPT" -title "${group} WGS" -alias_file "$alias_file" "$taxid"; then
        echo "  ✓ Successfully created alias file: ${alias_file}.nvl"
        
        # Check if the alias file was created and has content
        if [ -f "${alias_file}.nvl" ]; then
            project_count=$(wc -l < "${alias_file}.nvl" 2>/dev/null || echo "0")
            echo "  ✓ Found $project_count WGS projects for $group"
            
            # Show first few projects as example
            if [ "$project_count" -gt 0 ]; then
                echo "  Sample projects:"
                head -5 "${alias_file}.nvl" | sed 's/^/    /'
                if [ "$project_count" -gt 5 ]; then
                    echo "    ... and $(($project_count - 5)) more projects"
                fi
            fi
        else
            echo "  ⚠ Alias file not created - no WGS projects found for $group"
        fi
    else
        echo "  ✗ Failed to process $group"
    fi
    
    # Small delay to be nice to NCBI servers
    sleep 2
done

echo
echo "2. Summary of WGS projects found:"
echo "================================="

total_projects=0
for group in "${!TEST_GROUPS[@]}"; do
    alias_file="test_results/${group,,}_wgs.nvl"
    if [ -f "$alias_file" ]; then
        count=$(wc -l < "$alias_file")
        total_projects=$((total_projects + count))
        echo "$group: $count WGS projects"
    else
        echo "$group: No projects found"
    fi
done

echo "Total WGS projects across all test groups: $total_projects"

echo
echo "3. Next steps:"
echo "=============="
if [ $total_projects -gt 0 ]; then
    echo "✓ WGS projects found! Ready for BLAST database creation."
    echo "✓ Need VDB-enabled BLAST+ tools (blastn_vdb, tblastn_vdb) for searching."
    echo "✓ Can proceed with downloading and setting up VDB-enabled tools."
    
    # Create a summary file
    cat > test_results/wgs_summary.txt << EOF
WGS Download Test Summary
========================
Date: $(date)
Total taxonomy groups tested: ${#TEST_GROUPS[@]}
Total WGS projects found: $total_projects

Groups tested:
EOF
    
    for group in "${!TEST_GROUPS[@]}"; do
        taxid="${TEST_GROUPS[$group]}"
        alias_file="test_results/${group,,}_wgs.nvl"
        if [ -f "$alias_file" ]; then
            count=$(wc -l < "$alias_file")
            echo "- $group (taxid: $taxid): $count projects" >> test_results/wgs_summary.txt
        else
            echo "- $group (taxid: $taxid): No projects found" >> test_results/wgs_summary.txt
        fi
    done
    
    echo
    echo "Summary saved to: test_results/wgs_summary.txt"
else
    echo "⚠ No WGS projects found. May need to:"
    echo "  - Check internet connectivity"
    echo "  - Try different taxonomy IDs"
    echo "  - Verify taxid2wgs.pl script is working correctly"
fi

echo
echo "=== WGS test completed at $(date) ==="
echo "Log saved to: $LOG_FILE"
