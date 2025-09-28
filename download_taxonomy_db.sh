#!/bin/bash

# Script to download NCBI taxonomy database and extract eukaryotic taxonomy IDs
# For deep-sea eDNA biodiversity analysis

set -e  # Exit on any error

echo "=== NCBI Taxonomy Database Download Script ==="
echo "Purpose: Extract eukaryotic taxonomy IDs for deep-sea eDNA analysis"
echo

# Create directories
mkdir -p taxonomy_data
mkdir -p logs

# Log file
LOG_FILE="logs/taxonomy_download_$(date +%Y%m%d_%H%M%S).log"
exec 1> >(tee -a "$LOG_FILE")
exec 2> >(tee -a "$LOG_FILE" >&2)

echo "Starting download at $(date)"
echo "Log file: $LOG_FILE"
echo

# Download NCBI taxonomy database
echo "1. Downloading NCBI taxonomy database..."
cd taxonomy_data

if [ ! -f "taxdump.tar.gz" ]; then
    echo "   Downloading taxdump.tar.gz..."
    wget -v https://ftp.ncbi.nlm.nih.gov/pub/taxonomy/taxdump.tar.gz
    echo "   Download completed."
else
    echo "   taxdump.tar.gz already exists, skipping download."
fi

# Extract taxonomy files
echo
echo "2. Extracting taxonomy files..."
if [ ! -f "nodes.dmp" ] || [ ! -f "names.dmp" ]; then
    echo "   Extracting taxdump.tar.gz..."
    tar -xzf taxdump.tar.gz
    echo "   Extraction completed."
    echo "   Files extracted:"
    ls -la *.dmp
else
    echo "   Taxonomy files already extracted."
fi

echo
echo "3. Analyzing taxonomy structure..."

# Count total number of taxonomy IDs
total_taxids=$(wc -l < nodes.dmp)
echo "   Total taxonomy IDs in database: $total_taxids"

# Find eukaryotic lineages
echo
echo "4. Extracting eukaryotic taxonomy IDs..."

# Create a Python script to parse taxonomy and find eukaryotic IDs
cat > parse_eukaryotes.py << 'EOF'
#!/usr/bin/env python3
"""
Parse NCBI taxonomy database to extract eukaryotic taxonomy IDs
"""

import sys
from collections import defaultdict

def load_taxonomy():
    """Load taxonomy structure from nodes.dmp and names.dmp"""
    print("Loading taxonomy structure...")
    
    # Load nodes (parent-child relationships)
    parent_map = {}
    rank_map = {}
    
    with open('nodes.dmp', 'r') as f:
        for line in f:
            parts = [p.strip() for p in line.split('\t|\t')]
            taxid = int(parts[0])
            parent_id = int(parts[1])
            rank = parts[2]
            
            parent_map[taxid] = parent_id
            rank_map[taxid] = rank
    
    # Load names
    name_map = {}
    with open('names.dmp', 'r') as f:
        for line in f:
            parts = [p.strip() for p in line.split('\t|\t')]
            taxid = int(parts[0])
            name = parts[1]
            name_type = parts[3].rstrip('\t|')
            
            if name_type == 'scientific name':
                name_map[taxid] = name
    
    print(f"Loaded {len(parent_map)} taxonomy nodes")
    print(f"Loaded {len(name_map)} scientific names")
    
    return parent_map, rank_map, name_map

def find_descendants(taxid, parent_map):
    """Find all descendants of a given taxonomy ID"""
    descendants = set()
    to_check = [taxid]
    
    # Build reverse mapping (children of each parent)
    children_map = defaultdict(list)
    for child, parent in parent_map.items():
        children_map[parent].append(child)
    
    while to_check:
        current = to_check.pop()
        descendants.add(current)
        
        # Add all children
        for child in children_map[current]:
            if child not in descendants:
                to_check.append(child)
    
    return descendants

def main():
    parent_map, rank_map, name_map = load_taxonomy()
    
    # Find Eukaryota (taxid 2759)
    eukaryota_taxid = 2759
    if eukaryota_taxid not in parent_map:
        print("Error: Eukaryota (taxid 2759) not found in taxonomy!")
        sys.exit(1)
    
    print(f"\nEukaryota name: {name_map.get(eukaryota_taxid, 'Unknown')}")
    print("Finding all eukaryotic descendants...")
    
    # Find all eukaryotic taxonomy IDs
    eukaryotic_taxids = find_descendants(eukaryota_taxid, parent_map)
    
    print(f"Found {len(eukaryotic_taxids)} eukaryotic taxonomy IDs")
    
    # Save all eukaryotic taxids
    with open('eukaryotic_taxids_all.txt', 'w') as f:
        for taxid in sorted(eukaryotic_taxids):
            name = name_map.get(taxid, 'Unknown')
            rank = rank_map.get(taxid, 'Unknown')
            f.write(f"{taxid}\t{name}\t{rank}\n")
    
    print("Saved all eukaryotic taxids to: eukaryotic_taxids_all.txt")
    
    # Extract specific groups mentioned in problem statement
    target_groups = {
        'Protists': [33634, 4751],  # Various protist groups
        'Cnidaria': [6073],
        'Metazoa': [33208],
        'Porifera': [6040],         # Sponges
        'Mollusca': [6447],
        'Arthropoda': [6656],
        'Ciliophora': [5878],       # Ciliated protists
    }
    
    print("\nExtracting specific marine/deep-sea relevant groups:")
    
    with open('marine_eukaryotic_groups.txt', 'w') as f:
        f.write("# Marine and Deep-sea Eukaryotic Groups\n")
        f.write("# Format: Group_Name\tTaxID\tScientific_Name\tRank\n")
        
        for group_name, taxids in target_groups.items():
            f.write(f"\n# {group_name}\n")
            for taxid in taxids:
                if taxid in eukaryotic_taxids:
                    name = name_map.get(taxid, 'Unknown')
                    rank = rank_map.get(taxid, 'Unknown')
                    f.write(f"{group_name}\t{taxid}\t{name}\t{rank}\n")
                    
                    # Find some key descendants for this group
                    descendants = find_descendants(taxid, parent_map)
                    species_count = sum(1 for tid in descendants if rank_map.get(tid) == 'species')
                    f.write(f"# -> {len(descendants)} total descendants, {species_count} species\n")
    
    print("Saved marine groups to: marine_eukaryotic_groups.txt")
    
    # Summary statistics
    print(f"\n=== SUMMARY ===")
    print(f"Total eukaryotic taxids: {len(eukaryotic_taxids)}")
    
    rank_counts = defaultdict(int)
    for taxid in eukaryotic_taxids:
        rank = rank_map.get(taxid, 'unknown')
        rank_counts[rank] += 1
    
    print("Breakdown by taxonomic rank:")
    for rank, count in sorted(rank_counts.items(), key=lambda x: x[1], reverse=True):
        print(f"  {rank}: {count}")

if __name__ == "__main__":
    main()
EOF

# Run the Python script
echo "   Running taxonomy parser..."
python3 parse_eukaryotes.py

echo
echo "5. Summary of extracted data:"
echo "   - eukaryotic_taxids_all.txt: Complete list of all eukaryotic taxonomy IDs"
echo "   - marine_eukaryotic_groups.txt: Specific groups relevant to marine/deep-sea research"

if [ -f "eukaryotic_taxids_all.txt" ]; then
    total_euk_taxids=$(wc -l < eukaryotic_taxids_all.txt)
    echo "   - Total eukaryotic taxids extracted: $total_euk_taxids"
fi

echo
echo "=== Download and extraction completed at $(date) ==="
echo "Log saved to: $LOG_FILE"
