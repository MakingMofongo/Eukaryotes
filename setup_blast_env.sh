#!/bin/bash
# Setup script to use VDB-enabled BLAST+ tools

export PATH="/home/rasheed/Downloads/Eukaryotes/blast_tools/ncbi-blast-2.17.0+/bin:$PATH"
export BLASTDB="/home/rasheed/Downloads/Eukaryotes/wgs_data"

echo "BLAST+ VDB environment configured:"
echo "PATH updated to include: /home/rasheed/Downloads/Eukaryotes/blast_tools/ncbi-blast-2.17.0+/bin"
echo "BLASTDB: $BLASTDB"
echo

# Test VDB tools
echo "Testing VDB tools availability:"
for tool in blastn_vdb tblastn_vdb blast_formatter_vdb; do
    if command -v $tool &> /dev/null; then
        version_info=$($tool -version 2>/dev/null | head -1 || echo "Available")
        echo "✓ $tool: $version_info"
    else
        echo "✗ $tool: not found"
    fi
done
