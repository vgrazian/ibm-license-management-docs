#!/bin/bash
# Generate PNG and SVG images from Mermaid diagram files
# Author: Valerio Graziani <valerio.graziani@it.ibm.com>

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}IBM License Management - Diagram Generator${NC}"
echo "=============================================="
echo ""

# Check if mmdc (Mermaid CLI) is installed
if ! command -v mmdc &> /dev/null; then
    echo -e "${RED}Error: Mermaid CLI (mmdc) is not installed${NC}"
    echo ""
    echo "Install it with:"
    echo "  npm install -g @mermaid-js/mermaid-cli"
    echo ""
    exit 1
fi

echo -e "${GREEN}✓${NC} Mermaid CLI found"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Generate diagrams
echo "Generating diagrams..."
echo ""

# Architecture Diagram
echo -e "${YELLOW}→${NC} Generating architecture-diagram.png..."
mmdc -i architecture-diagram.mmd -o architecture-diagram.png -w 1920 -H 1080 -b transparent
echo -e "${GREEN}✓${NC} architecture-diagram.png created"

echo -e "${YELLOW}→${NC} Generating architecture-diagram.svg..."
mmdc -i architecture-diagram.mmd -o architecture-diagram.svg -b transparent
echo -e "${GREEN}✓${NC} architecture-diagram.svg created"

echo ""

# Ansible Architecture Diagram
echo -e "${YELLOW}→${NC} Generating ansible-architecture-diagram.png..."
mmdc -i ansible-architecture-diagram.mmd -o ansible-architecture-diagram.png -w 1920 -H 1080 -b transparent
echo -e "${GREEN}✓${NC} ansible-architecture-diagram.png created"

echo -e "${YELLOW}→${NC} Generating ansible-architecture-diagram.svg..."
mmdc -i ansible-architecture-diagram.mmd -o ansible-architecture-diagram.svg -b transparent
echo -e "${GREEN}✓${NC} ansible-architecture-diagram.svg created"

echo ""

# Report Pipeline Diagram
echo -e "${YELLOW}→${NC} Generating report-pipeline-diagram.png..."
mmdc -i report-pipeline-diagram.mmd -o report-pipeline-diagram.png -w 1920 -H 1080 -b transparent
echo -e "${GREEN}✓${NC} report-pipeline-diagram.png created"

echo -e "${YELLOW}→${NC} Generating report-pipeline-diagram.svg..."
mmdc -i report-pipeline-diagram.mmd -o report-pipeline-diagram.svg -b transparent
echo -e "${GREEN}✓${NC} report-pipeline-diagram.svg created"

echo ""
echo -e "${GREEN}✓ All diagrams generated successfully!${NC}"
echo ""
echo "Generated files:"
echo "  - architecture-diagram.png (1920x1080)"
echo "  - architecture-diagram.svg"
echo "  - ansible-architecture-diagram.png (1920x1080)"
echo "  - ansible-architecture-diagram.svg"
echo "  - report-pipeline-diagram.png (1920x1080)"
echo "  - report-pipeline-diagram.svg"
echo ""
echo "You can now use these images in your presentation."

# Made with Bob
