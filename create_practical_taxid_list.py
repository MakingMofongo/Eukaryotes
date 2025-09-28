#!/usr/bin/env python3
"""
Create a practical taxonomy ID list for deep-sea eDNA research.
Focus on higher-level groups that are more likely to have WGS data available.
"""

def create_practical_deep_sea_taxids():
    """Create a practical list of taxonomy IDs for deep-sea eDNA research"""
    
    # Focus on higher taxonomic levels that are more likely to have WGS data
    # Based on the problem statement requirements
    practical_taxids = {
        # Major eukaryotic groups mentioned in problem statement
        'Eukaryota_domain': 2759,
        
        # Protists (diverse unicellular eukaryotes)
        'Stramenopiles': 33634,      # Major protist group, includes diatoms
        'Alveolata': 33630,          # Includes ciliates, dinoflagellates  
        'Rhizaria': 543769,          # Includes foraminifera, radiolaria
        'Amoebozoa': 554915,         # Amoeboid protists
        'Excavata': 2611341,         # Flagellated protists
        
        # Cnidarians (mentioned in problem statement)
        'Cnidaria': 6073,            # Corals, jellyfish, anemones
        'Anthozoa': 6101,            # Corals and sea anemones
        'Scyphozoa': 6145,           # True jellyfish
        'Hydrozoa': 6074,            # Hydroids
        
        # Metazoans (multicellular animals)
        'Metazoa': 33208,            # All animals
        'Porifera': 6040,            # Sponges (very common in deep sea)
        'Mollusca': 6447,            # Mollusks
        'Arthropoda': 6656,          # Crustaceans, etc.
        'Echinodermata': 7586,       # Sea stars, sea urchins
        'Annelida': 6340,            # Segmented worms
        'Nematoda': 6231,            # Roundworms
        
        # Marine-specific groups
        'Foraminifera': 33073,       # Important marine protists
        'Radiolaria': 2159,          # Marine protists with silica shells
        'Ciliophora': 5878,          # Ciliated protists
        'Dinoflagellata': 2864,      # Marine flagellates
        'Bacillariophyta': 2836,     # Diatoms
        
        # Fungi (mentioned in marine groups)
        'Fungi': 4751,               # May include marine fungi
        'Ascomycota': 4890,          # Largest fungal phylum
        'Basidiomycota': 5204,       # Mushrooms and relatives
    }
    
    return practical_taxids

def main():
    print("=== Creating Practical Deep-Sea Taxonomy ID List ===")
    print("Focus on higher-level groups likely to have WGS data available\n")
    
    taxids = create_practical_deep_sea_taxids()
    
    # Save to file
    with open('taxonomy_data/practical_deep_sea_taxids.txt', 'w') as f:
        f.write("# Practical Deep-Sea Taxonomy IDs for eDNA Research\n")
        f.write("# Focus on higher taxonomic levels with available WGS data\n")
        f.write(f"# Generated: {__import__('datetime').datetime.now()}\n")
        f.write(f"# Total entries: {len(taxids)}\n")
        f.write("# Format: Group_Name\tTaxID\tDescription\n\n")
        
        # Group by category
        categories = {
            'Core Groups': ['Eukaryota_domain'],
            'Protists': ['Stramenopiles', 'Alveolata', 'Rhizaria', 'Amoebozoa', 'Excavata', 
                        'Foraminifera', 'Radiolaria', 'Ciliophora', 'Dinoflagellata', 'Bacillariophyta'],
            'Cnidarians': ['Cnidaria', 'Anthozoa', 'Scyphozoa', 'Hydrozoa'],
            'Metazoans': ['Metazoa', 'Porifera', 'Mollusca', 'Arthropoda', 'Echinodermata', 'Annelida', 'Nematoda'],
            'Fungi': ['Fungi', 'Ascomycota', 'Basidiomycota']
        }
        
        descriptions = {
            'Eukaryota_domain': 'All eukaryotic organisms',
            'Stramenopiles': 'Major protist group including diatoms',
            'Alveolata': 'Protists including ciliates and dinoflagellates',
            'Rhizaria': 'Protists including foraminifera and radiolaria',
            'Amoebozoa': 'Amoeboid protists',
            'Excavata': 'Flagellated protists',
            'Cnidaria': 'Corals, jellyfish, sea anemones',
            'Anthozoa': 'Corals and sea anemones',
            'Scyphozoa': 'True jellyfish',
            'Hydrozoa': 'Hydroids and small jellyfish',
            'Metazoa': 'All multicellular animals',
            'Porifera': 'Sponges (abundant in deep sea)',
            'Mollusca': 'Mollusks (snails, clams, squid)',
            'Arthropoda': 'Crustaceans and relatives',
            'Echinodermata': 'Sea stars, sea urchins, sea cucumbers',
            'Annelida': 'Segmented worms',
            'Nematoda': 'Roundworms',
            'Foraminifera': 'Shelled marine protists',
            'Radiolaria': 'Marine protists with silica shells',
            'Ciliophora': 'Ciliated protists',
            'Dinoflagellata': 'Marine flagellates',
            'Bacillariophyta': 'Diatoms',
            'Fungi': 'All fungi including marine species',
            'Ascomycota': 'Largest fungal phylum',
            'Basidiomycota': 'Mushrooms and relatives'
        }
        
        for category, groups in categories.items():
            f.write(f"\n# {category}\n")
            for group in groups:
                if group in taxids:
                    taxid = taxids[group]
                    desc = descriptions.get(group, 'Marine/deep-sea relevant group')
                    f.write(f"{group}\t{taxid}\t{desc}\n")
    
    print(f"Created practical taxonomy ID list: taxonomy_data/practical_deep_sea_taxids.txt")
    print(f"Total groups: {len(taxids)}")
    
    # Create a priority subset for immediate testing
    priority_subset = {
        'Cnidaria': 6073,           # Corals, jellyfish - mentioned in problem statement
        'Porifera': 6040,           # Sponges - very common in deep sea
        'Ciliophora': 5878,         # Ciliated protists - important for eDNA
        'Foraminifera': 33073,      # Marine protists - key eDNA targets
        'Mollusca': 6447,           # Mollusks - diverse marine group
        'Stramenopiles': 33634,     # Major protist group
    }
    
    with open('taxonomy_data/priority_subset_taxids.txt', 'w') as f:
        f.write("# Priority Subset for Immediate Testing\n")
        f.write("# Groups most likely to have WGS data and be relevant for deep-sea eDNA\n")
        f.write(f"# Generated: {__import__('datetime').datetime.now()}\n")
        f.write("# Format: Group_Name\tTaxID\n\n")
        
        for group, taxid in priority_subset.items():
            f.write(f"{group}\t{taxid}\n")
    
    print(f"Created priority subset: taxonomy_data/priority_subset_taxids.txt")
    print(f"Priority groups: {len(priority_subset)}")
    
    print(f"\n=== SUMMARY ===")
    print("✓ Created practical taxonomy ID lists focused on groups likely to have WGS data")
    print("✓ Organized by biological categories relevant to deep-sea eDNA research")
    print("✓ Includes both broad groups (for comprehensive coverage) and specific groups (for targeted analysis)")
    print(f"✓ Ready to download WGS data for {len(taxids)} taxonomic groups")
    
    return taxids, priority_subset

if __name__ == "__main__":
    main()
