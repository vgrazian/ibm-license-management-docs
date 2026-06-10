# IBM License Management Solution Documentation

Comprehensive documentation and presentation materials for IBM License Management tools (ILMT, ILS, ILR) deployment and operations.

## 📋 Overview

This repository contains complete technical documentation and customer-facing presentation materials for implementing IBM License Management solutions in hybrid infrastructure environments (Kubernetes clusters and virtual machines).

## 📁 Repository Structure

```
.
├── IBM-License-Management-Documentation.md    # Complete technical reference
├── IBM-License-Management-Presentation.md     # Marp presentation (26 slides)
├── diagrams/                                  # Mermaid diagram sources
│   ├── architecture-diagram.mmd
│   ├── ansible-architecture-diagram.mmd
│   ├── report-pipeline-diagram.mmd
│   ├── generate-diagrams.sh                  # Diagram generation script
│   └── README.md                             # Diagram documentation
├── schemas-architecture-diagram.drawio.png    # DrawIO architecture diagram
├── schemas-ansible-architecture-diagram.drawio.png
└── schemas-report-pipeline-diagram.drawio.png
```

## 🎯 Key Components

### Documentation
- **IBM-License-Management-Documentation.md**: 2000+ line comprehensive technical reference covering:
  - ILMT (IBM License Metric Tool) for VMs
  - ILS (IBM License Service) for Kubernetes
  - ILR (IBM License Reporter) for aggregation
  - Network requirements and firewall rules
  - Complete Ansible playbooks for automated deployment
  - Scheduling, reporting, and compliance procedures

### Presentation
- **IBM-License-Management-Presentation.md**: Customer-facing Marp presentation with:
  - 26 optimized slides
  - IBM branding and color scheme
  - DrawIO architecture diagrams
  - Focus on solution overview and value proposition
  - Deployment approaches and best practices

### Diagrams
- **Mermaid Diagrams**: Version-controlled diagram sources
- **DrawIO Diagrams**: Professional architecture schemas
- **Generation Scripts**: Automated PNG/SVG generation

## 🚀 Quick Start

### Viewing the Presentation

```bash
# Install Marp CLI
npm install -g @marp-team/marp-cli

# Generate PDF
marp IBM-License-Management-Presentation.md --pdf --allow-local-files

# Generate HTML
marp IBM-License-Management-Presentation.md --html --allow-local-files

# Watch mode for live editing
marp -w IBM-License-Management-Presentation.md
```

### Generating Diagrams

```bash
# Install Mermaid CLI
npm install -g @mermaid-js/mermaid-cli

# Generate all diagrams
cd diagrams
./generate-diagrams.sh
```

## 📊 Target Infrastructure

This solution is designed for:
- **Kubernetes Clusters**: GKE and vanilla Kubernetes
- **Virtual Machines**: Linux and Windows VMs
- **IBM Products**: Standalone installations (not Cloud Paks)
- **Automation**: Ansible-based deployment (no BigFix or OpenShift)

## 🔧 Technologies Covered

- **ILMT**: PVU tracking for virtual machines
- **ILS**: VPC tracking for containerized workloads
- **ILR**: Centralized reporting to IBM Cloud
- **Ansible**: Automated deployment and configuration
- **Kubernetes**: Container orchestration (GKE, vanilla K8s)

## 📝 License Metrics

- **PVU (Processor Value Unit)**: For virtual machine deployments
- **VPC (Virtual Processor Core)**: For containerized deployments

## 🎨 Presentation Features

- IBM color scheme (#0f62fe blue, #4589ff light blue)
- Professional 2-column layouts
- Optimized font sizes for readability
- DrawIO architecture diagrams
- Clear separation of IBM responsibilities vs customer responsibilities

## 👤 Author

**Valerio Graziani**  
IBM Senior Solution Architect  
IBM Expert Labs  
valerio.graziani@it.ibm.com

## 📅 Version History

- **v1.0.0** (June 2026): Initial release
  - Complete technical documentation
  - Customer presentation (26 slides)
  - Mermaid and DrawIO diagrams
  - Ansible automation playbooks

## 🔗 Related Resources

- [IBM License Metric Tool Documentation](https://ibm.com/docs/license-metric-tool)
- [IBM License Service Documentation](https://ibm.com/docs/cloud-paks)
- [IBM License Reporter Documentation](https://ibm.com/docs/license-reporter)

## 📄 License

© IBM Corporation 2026. All rights reserved.

This documentation is proprietary to IBM and intended for authorized use only.

---

**Made with Bob** 🤖