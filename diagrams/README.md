# Mermaid Diagrams for IBM License Management Presentation

This directory contains standalone Mermaid diagram files extracted from the presentation.

## Files

### 1. architecture-diagram.mmd
**Purpose:** Shows the complete IBM License Management architecture
**Used in:** Slide "Architecture & Deployment Model"
**Description:** Illustrates the deployment of ILMT, ILS, and ILR across Kubernetes clusters, VMs, and central management, with data flow to IBM Cloud.

### 2. ansible-architecture-diagram.mmd
**Purpose:** Shows the Ansible-based deployment architecture
**Used in:** Slide "Ansible Architecture"
**Description:** Illustrates centralized control from Ansible Control Node deploying to Linux VMs, Windows VMs, and Kubernetes clusters.

### 3. report-pipeline-diagram.mmd
**Purpose:** Shows the automated report generation and storage pipeline
**Used in:** Slide "Report Generation & Conservation"
**Description:** Illustrates how reports are collected from ILMT, ILS, and ILR, uploaded to Google Cloud Storage, with lifecycle management and monitoring.

## Rendering Diagrams

### Using Mermaid CLI

```bash
# Install Mermaid CLI
npm install -g @mermaid-js/mermaid-cli

# Generate PNG images
mmdc -i architecture-diagram.mmd -o architecture-diagram.png -w 1920 -H 1080
mmdc -i ansible-architecture-diagram.mmd -o ansible-architecture-diagram.png -w 1920 -H 1080
mmdc -i report-pipeline-diagram.mmd -o report-pipeline-diagram.png -w 1920 -H 1080

# Generate SVG images (recommended for presentations)
mmdc -i architecture-diagram.mmd -o architecture-diagram.svg
mmdc -i ansible-architecture-diagram.mmd -o ansible-architecture-diagram.svg
mmdc -i report-pipeline-diagram.mmd -o report-pipeline-diagram.svg
```

### Using Online Tools

1. **Mermaid Live Editor:** https://mermaid.live/
   - Copy diagram content
   - Paste into editor
   - Export as PNG or SVG

2. **VS Code Extension:** Mermaid Preview
   - Install "Markdown Preview Mermaid Support" extension
   - Open .mmd file
   - Right-click → "Export Diagram"

### Using Marp

If you want to keep diagrams in the presentation but render them properly:

```bash
# Install Marp CLI with Mermaid support
npm install -g @marp-team/marp-cli

# Generate presentation with diagrams
marp IBM-License-Management-Presentation.md --pdf --allow-local-files
```

## Integration with Presentation

To use rendered images in the presentation, replace the Mermaid code blocks with image references:

```markdown
# Before (Mermaid code)
```mermaid
graph TB
...
```

# After (Image reference)
![Architecture Diagram](diagrams/architecture-diagram.png)
```

## Color Scheme

The diagrams use IBM's color palette:
- **IBM Blue:** #0f62fe (Primary)
- **IBM Red:** #da1e28 (Emphasis)
- **IBM Orange:** #ff832b (Highlights)

## Author

**Valerio Graziani**  
IBM Senior Solution Architect  
valerio.graziani@it.ibm.com