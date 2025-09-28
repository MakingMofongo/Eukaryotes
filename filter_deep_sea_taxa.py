#!/usr/bin/env python3
"""
Filter taxonomy IDs for deep-sea eDNA research based on problem statement requirements.

Focus on:
- Protists (diverse unicellular eukaryotes)
- Cnidarians (corals, jellyfish, anemones)
- Metazoans (especially deep-sea groups)
- Marine-specific taxa
- Organisms likely to be found in deep-sea environments
"""

import sys
import os
from collections import defaultdict

def load_eukaryotic_taxa():
    """Load all eukaryotic taxonomy data"""
    taxa_file = "taxonomy_data/eukaryotic_taxids_all.txt"
    
    if not os.path.exists(taxa_file):
        print(f"Error: {taxa_file} not found!")
        sys.exit(1)
    
    taxa_data = {}
    print(f"Loading eukaryotic taxonomy data from {taxa_file}...")
    
    with open(taxa_file, 'r') as f:
        for line_num, line in enumerate(f, 1):
            if line_num % 100000 == 0:
                print(f"  Processed {line_num:,} entries...")
            
            parts = line.strip().split('\t')
            if len(parts) >= 3:
                taxid = int(parts[0])
                name = parts[1]
                rank = parts[2]
                taxa_data[taxid] = {'name': name, 'rank': rank}
    
    print(f"Loaded {len(taxa_data):,} eukaryotic taxa")
    return taxa_data

def filter_deep_sea_relevant_taxa(taxa_data):
    """Filter taxa relevant to deep-sea eDNA research"""
    
    # Keywords indicating deep-sea/marine relevance
    marine_keywords = [
        'marine', 'deep', 'abyssal', 'bathyal', 'pelagic', 'benthic', 
        'hydrothermal', 'seamount', 'oceanic', 'bathypelagic', 'mesopelagic',
        'sea', 'ocean', 'coral', 'sponge', 'jellyfish', 'anemone'
    ]
    
    # Taxonomic groups of high interest for deep-sea research
    priority_groups = {
        # Major marine protist groups
        'foraminifera', 'radiolaria', 'acantharia', 'dinoflagellate', 
        'diatom', 'coccolithophore', 'ciliate', 'flagellate',
        
        # Key metazoan groups
        'cnidaria', 'porifera', 'mollusca', 'arthropoda', 'echinodermata',
        'annelida', 'nematoda', 'platyhelminthes', 'ctenophora',
        
        # Deep-sea specific groups
        'xenophyophore', 'gromiid', 'komokiacea'
    }
    
    filtered_taxa = {}
    
    print("Filtering taxa for deep-sea relevance...")
    
    for taxid, data in taxa_data.items():
        name_lower = data['name'].lower()
        rank = data['rank']
        
        # Include if name contains marine/deep-sea keywords
        marine_match = any(keyword in name_lower for keyword in marine_keywords)
        
        # Include if name contains priority taxonomic groups
        priority_match = any(group in name_lower for group in priority_groups)
        
        # Include specific ranks that are useful for eDNA analysis
        useful_rank = rank in ['species', 'genus', 'family', 'order', 'class', 'phylum']
        
        if (marine_match or priority_match) and useful_rank:
            filtered_taxa[taxid] = {
                'name': data['name'],
                'rank': rank,
                'marine_keywords': [kw for kw in marine_keywords if kw in name_lower],
                'priority_groups': [pg for pg in priority_groups if pg in name_lower]
            }
    
    print(f"Filtered to {len(filtered_taxa):,} deep-sea relevant taxa")
    return filtered_taxa

def categorize_by_research_priority(filtered_taxa):
    """Categorize taxa by research priority for deep-sea eDNA"""
    
    categories = {
        'high_priority': {},      # Core deep-sea groups
        'medium_priority': {},    # Marine groups
        'protists': {},          # All protist groups
        'metazoans': {},         # All metazoan groups
        'novel_candidates': {}   # Potentially novel/rare groups
    }
    
    # Define category criteria
    high_priority_terms = ['deep', 'abyssal', 'bathyal', 'hydrothermal', 'seamount']
    protist_terms = ['ciliate', 'flagellate', 'foraminifera', 'radiolaria', 'diatom', 'dinoflagellate']
    metazoan_terms = ['cnidaria', 'porifera', 'mollusca', 'arthropoda', 'echinodermata', 'annelida']
    
    for taxid, data in filtered_taxa.items():
        name_lower = data['name'].lower()
        
        # High priority: explicitly deep-sea terms
        if any(term in name_lower for term in high_priority_terms):
            categories['high_priority'][taxid] = data
        
        # Protists
        elif any(term in name_lower for term in protist_terms) or data['rank'] in ['species', 'genus'] and 'protist' in name_lower:
            categories['protists'][taxid] = data
        
        # Metazoans  
        elif any(term in name_lower for term in metazoan_terms):
            categories['metazoans'][taxid] = data
        
        # Medium priority: general marine terms
        elif any(term in name_lower for term in ['marine', 'sea', 'ocean']):
            categories['medium_priority'][taxid] = data
        
        # Novel candidates: unusual or rare groups
        else:
            categories['novel_candidates'][taxid] = data
    
    return categories

def create_download_lists(categories, max_per_category=None):
    """Create taxonomy ID lists for downloading WGS data"""
    
    download_lists = {}
    
    for category, taxa in categories.items():
        if not taxa:
            continue
            
        # Sort by rank priority (species > genus > family > order > class > phylum)
        rank_priority = {'species': 1, 'genus': 2, 'family': 3, 'order': 4, 'class': 5, 'phylum': 6}
        
        sorted_taxa = sorted(taxa.items(), 
                           key=lambda x: (rank_priority.get(x[1]['rank'], 10), x[1]['name']))
        
        # Limit if specified
        if max_per_category:
            sorted_taxa = sorted_taxa[:max_per_category]
        
        download_lists[category] = sorted_taxa
        
        # Save to file
        filename = f"taxonomy_data/{category}_taxids.txt"
        with open(filename, 'w') as f:
            f.write(f"# {category.replace('_', ' ').title()} Taxonomy IDs for Deep-Sea eDNA Research\n")
            f.write(f"# Generated: {__import__('datetime').datetime.now()}\n")
            f.write(f"# Total entries: {len(sorted_taxa)}\n")
            f.write("# Format: TaxID\tScientific_Name\tRank\tKeywords\n\n")
            
            for taxid, data in sorted_taxa:
                keywords = ', '.join(data.get('marine_keywords', []) + data.get('priority_groups', []))
                f.write(f"{taxid}\t{data['name']}\t{data['rank']}\t{keywords}\n")
        
        print(f"Saved {len(sorted_taxa)} {category} taxa to {filename}")
    
    return download_lists

def main():
    print("=== Deep-Sea eDNA Taxonomy ID Filter ===")
    print("Filtering eukaryotic taxa for deep-sea research relevance\n")
    
    # Load all eukaryotic taxa
    taxa_data = load_eukaryotic_taxa()
    
    # Filter for deep-sea relevance
    filtered_taxa = filter_deep_sea_relevant_taxa(taxa_data)
    
    # Categorize by research priority
    categories = categorize_by_research_priority(filtered_taxa)
    
    # Print summary
    print(f"\n=== FILTERING RESULTS ===")
    total_filtered = sum(len(taxa) for taxa in categories.values())
    print(f"Total taxa after filtering: {total_filtered:,} (from {len(taxa_data):,} original)")
    
    for category, taxa in categories.items():
        if taxa:
            print(f"- {category.replace('_', ' ').title()}: {len(taxa):,} taxa")
    
    # Create download lists (limit for initial testing)
    print(f"\n=== CREATING DOWNLOAD LISTS ===")
    download_lists = create_download_lists(categories, max_per_category=50)  # Limit for testing
    
    # Create a combined priority list for immediate use
    priority_taxa = []
    
    # Add high priority first
    if 'high_priority' in download_lists:
        priority_taxa.extend(download_lists['high_priority'][:10])  # Top 10 high priority
    
    # Add some protists (key for eDNA)
    if 'protists' in download_lists:
        priority_taxa.extend(download_lists['protists'][:15])  # Top 15 protists
    
    # Add some metazoans
    if 'metazoans' in download_lists:
        priority_taxa.extend(download_lists['metazoans'][:15])  # Top 15 metazoans
    
    # Save priority list for immediate WGS download
    with open('taxonomy_data/priority_deep_sea_taxids.txt', 'w') as f:
        f.write("# Priority Deep-Sea Taxonomy IDs for Immediate WGS Download\n")
        f.write(f"# Generated: {__import__('datetime').datetime.now()}\n")
        f.write(f"# Total entries: {len(priority_taxa)}\n")
        f.write("# Format: TaxID\tScientific_Name\tRank\n\n")
        
        for taxid, data in priority_taxa:
            f.write(f"{taxid}\t{data['name']}\t{data['rank']}\n")
    
    print(f"Created priority list: taxonomy_data/priority_deep_sea_taxids.txt ({len(priority_taxa)} taxa)")
    
    print(f"\n=== NEXT STEPS ===")
    print("1. Review the filtered taxonomy lists")
    print("2. Use priority_deep_sea_taxids.txt for initial WGS downloads")
    print("3. Run: perl taxid2wgs.pl -title 'Deep Sea Priority' -alias_file deep_sea_priority <taxid>")
    print("4. Expand to other categories as needed")
    
    return download_lists

if __name__ == "__main__":
    main()
