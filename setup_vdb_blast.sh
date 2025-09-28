#!/bin/bash

# Script to download and setup VDB-enabled BLAST+ tools
# Required for searching WGS archives directly

set -e  # Exit on any error

echo "=== Setting up VDB-enabled BLAST+ Tools ==="
echo "Required for searching WGS archives with taxonomy-specific alias files"
echo

# Create directories
mkdir -p blast_tools
mkdir -p logs

# Log file
LOG_FILE="logs/vdb_blast_setup_$(date +%Y%m%d_%H%M%S).log"
exec 1> >(tee -a "$LOG_FILE")
exec 2> >(tee -a "$LOG_FILE" >&2)

echo "Starting VDB BLAST+ setup at $(date)"
echo "Log file: $LOG_FILE"
echo

cd blast_tools

# Check current BLAST version
echo "1. Checking current BLAST installation..."
if command -v blastn &> /dev/null; then
    current_version=$(blastn -version | head -1)
    echo "Current BLAST version: $current_version"
else
    echo "BLAST not found in PATH"
fi

echo
echo "2. Downloading latest BLAST+ with VDB support..."

# Get the latest BLAST+ version
BLAST_URL="https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/"
echo "Checking latest BLAST+ version at: $BLAST_URL"

# Download for Linux x64
BLAST_FILE="ncbi-blast-2.16.0+-x64-linux.tar.gz"
DOWNLOAD_URL="${BLAST_URL}${BLAST_FILE}"

echo "Downloading: $DOWNLOAD_URL"

if [ ! -f "$BLAST_FILE" ]; then
    wget -v "$DOWNLOAD_URL"
    echo "Download completed."
else
    echo "BLAST+ archive already exists, skipping download."
fi

echo
echo "3. Extracting BLAST+ tools..."

if [ ! -d "ncbi-blast-2.16.0+" ]; then
    echo "Extracting $BLAST_FILE..."
    tar -xzf "$BLAST_FILE"
    echo "Extraction completed."
else
    echo "BLAST+ already extracted."
fi

echo
echo "4. Checking for VDB-enabled tools..."

BLAST_BIN_DIR="$(pwd)/ncbi-blast-2.16.0+/bin"
echo "BLAST+ bin directory: $BLAST_BIN_DIR"

# Check for VDB tools
VDB_TOOLS=("blastn_vdb" "tblastn_vdb")
vdb_found=0

for tool in "${VDB_TOOLS[@]}"; do
    if [ -f "$BLAST_BIN_DIR/$tool" ]; then
        echo "✓ Found: $tool"
        vdb_found=$((vdb_found + 1))
    else
        echo "✗ Missing: $tool"
    fi
done

echo
echo "5. Setting up environment..."

# Create a setup script for easy use
cat > ../setup_blast_env.sh << EOF
#!/bin/bash
# Setup script to use VDB-enabled BLAST+ tools

export PATH="$BLAST_BIN_DIR:\$PATH"
export BLASTDB="/home/rasheed/Downloads/Eukaryotes/wgs_data"

echo "BLAST+ VDB environment configured:"
echo "PATH: \$PATH"
echo "BLASTDB: \$BLASTDB"
echo

# Test VDB tools
echo "Testing VDB tools availability:"
for tool in blastn_vdb tblastn_vdb; do
    if command -v \$tool &> /dev/null; then
        echo "✓ \$tool: available"
    else
        echo "✗ \$tool: not found"
    fi
done
EOF

chmod +x ../setup_blast_env.sh

echo "Environment setup script created: setup_blast_env.sh"

echo
echo "6. Testing installation..."

# Source the environment and test
source ../setup_blast_env.sh

# Test basic BLAST tools
echo "Testing basic BLAST tools:"
if command -v blastn &> /dev/null; then
    blastn_version=$(blastn -version | head -1)
    echo "✓ blastn: $blastn_version"
else
    echo "✗ blastn: not found"
fi

# Test VDB tools
echo
echo "Testing VDB tools:"
for tool in blastn_vdb tblastn_vdb; do
    if command -v "$tool" &> /dev/null; then
        tool_version=$($tool -version 2>/dev/null | head -1 || echo "Version check failed")
        echo "✓ $tool: $tool_version"
    else
        echo "✗ $tool: not found in PATH"
    fi
done

echo
echo "7. Summary:"
echo "==========="

if [ $vdb_found -eq ${#VDB_TOOLS[@]} ]; then
    echo "✅ SUCCESS: All VDB-enabled BLAST+ tools are available!"
    echo
    echo "Ready to search WGS archives with your taxonomy-specific alias files:"
    echo "  - porifera_wgs.nvl (4 WGS projects)"
    echo "  - cnidaria_wgs.nvl (4 WGS projects)"  
    echo "  - ciliophora_wgs.nvl (4 WGS projects)"
    echo "  - mollusca_small_wgs.nvl (4 WGS projects)"
    echo
    echo "Usage example:"
    echo "  source setup_blast_env.sh"
    echo "  blastn_vdb -query your_sequences.fasta -db test_results/porifera_wgs -outfmt 7 -out results.out"
    echo
    echo "Next steps:"
    echo "  1. Prepare your eDNA query sequences"
    echo "  2. Run VDB BLAST searches against the WGS archives"
    echo "  3. Analyze results for novel deep-sea taxa"
else
    echo "⚠️  WARNING: Not all VDB tools found ($vdb_found/${#VDB_TOOLS[@]})"
    echo "You may need to:"
    echo "  - Check the BLAST+ version supports VDB"
    echo "  - Download a different BLAST+ package"
    echo "  - Install additional dependencies"
fi

echo
echo "=== VDB BLAST+ setup completed at $(date) ==="
echo "Log saved to: $LOG_FILE"
