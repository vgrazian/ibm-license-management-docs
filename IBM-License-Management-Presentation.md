---
marp: true
theme: default
paginate: true
header: 'IBM License Management Solution'
footer: 'Valerio Graziani - IBM Senior Solution Architect | © IBM 2026'
style: |
  section {
    background-color: #ffffff;
    color: #161616;
    font-size: 24px;
  }
  h1 {
    color: #0530AD;
    border-bottom: 3px solid #0530AD;
    padding-bottom: 10px;
    font-size: 42px;
  }
  h2 {
    color: #0f62fe;
    font-size: 32px;
  }
  h3 {
    font-size: 26px;
  }
  p, li {
    font-size: 22px;
    line-height: 1.4;
  }
  strong {
    color: #4589ff;
  }
  table {
    font-size: 18px;
  }
  code {
    font-size: 18px;
  }
  pre {
    font-size: 18px;
  }
  .columns {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 1rem;
  }
  .columns p, .columns li {
    font-size: 20px;
  }
---

# IBM License Management Solution
## Comprehensive Licensing for Hybrid Infrastructure

**Presented by:** Valerio Graziani  
**Role:** IBM Senior Solution Architect  
**Contact:** valerio.graziani@it.ibm.com  
**Date:** June 2026

---

# Agenda

1. **IBM Licensing Tools Overview**
2. **Architecture & Deployment Model**
3. **Deployment Approaches**
4. **Ansible-Based Automation**
5. **Customer Responsibilities**
6. **Scheduling Best Practices**
7. **Report Generation & Conservation**
8. **Next Steps**

---

# 1. IBM Licensing Tools Overview

## Three Core Components

| Tool | Purpose | Target Platform | Metric |
|------|---------|----------------|--------|
| **ILMT** | Track PVU usage on VMs | Linux/Windows VMs | PVU |
| **ILS** | Track VPC usage in containers | Kubernetes (GKE, Vanilla) | VPC |
| **ILR** | Aggregate & report to IBM | Single instance | Both |

**Key Point:** Complete coverage across your entire infrastructure

---

# ILMT - IBM License Metric Tool

## For Virtual Machines

**Purpose:**
- Tracks Processor Value Unit (PVU) consumption
- Monitors IBM software on Linux and Windows VMs
- Disconnected scanner architecture

**Key Features:**
- ✅ Automated software discovery
- ✅ PVU calculation based on processor type
- ✅ Scan result upload to central server
- ✅ Historical data retention

---

# ILS - IBM License Service

## For Kubernetes Containers

**Purpose:**
- Tracks Virtual Processor Core (VPC) consumption
- Monitors containerized IBM products
- Kubernetes-native operator

**Key Features:**
- ✅ Container-level license tracking
- ✅ Automatic pod discovery via annotations
- ✅ Real-time usage monitoring
- ✅ Multi-cluster support (GKE, Vanilla K8s)

---

# ILR - IBM License Reporter

## Central Aggregation & Reporting

<div class="columns">
<div>

**Purpose:**
- Consolidates data from ILMT and ILS
- Reports to IBM License Use Management
- Single source of truth

</div>
<div>

**Key Features:**
- ✅ Unified VPC + PVU reporting
- ✅ Automatic IBM Cloud uploads
- ✅ Compliance verification
- ✅ Audit-ready reports

</div>
</div>

---

# 2. Architecture & Deployment Model

![Architecture Diagram](diagrams/architecture-diagram.png)

**Note:** Diagram source available in `diagrams/architecture-diagram.mmd`

---

# Deployment Coverage

## Your Infrastructure

![Architecture Schema](schemas-architecture-diagram.drawio.png)

**Result:** Complete visibility across all platforms

---

# 3. Deployment Approaches

## Two Options Available

| Approach | Complexity | Time | Maintenance | Recommended For |
|----------|-----------|------|-------------|-----------------|
| **Manual** | High | Weeks | High | Small environments |
| **Ansible** | Low | Days | Low | **Your infrastructure** |

**Recommendation:** Ansible-based automation for your scale and complexity

---

# Manual Deployment

<div class="columns">
<div>

**Process:**
1. Install ILMT server
2. Deploy scanners to VMs
3. Configure K8s clusters
4. Deploy ILS operator
5. Configure ILR
6. Set up reporting

</div>
<div>

**Challenges:**
- ❌ Time-consuming (weeks)
- ❌ Error-prone
- ❌ Hard to maintain
- ❌ Difficult to scale
- ❌ No version control

</div>
</div>

---

# Ansible-Based Deployment

<div class="columns">
<div>

**Process:**
1. Define infrastructure in inventory
2. Run Ansible playbooks
3. Automated deployment
4. Consistent configuration
5. Automated verification

</div>
<div>

**Advantages:**
- ✅ Fast (hours vs weeks)
- ✅ Consistent & repeatable
- ✅ Version controlled
- ✅ Easy to scale
- ✅ Self-documenting

</div>
</div>

---

# 4. Ansible-Based Automation

## Why Ansible?

<div class="columns">
<div>

### Technical Benefits
- **Agentless:** No software on targets
- **Idempotent:** Safe to re-run
- **Declarative:** Define desired state
- **Extensible:** Custom modules
- **Multi-platform:** Linux, Windows, K8s

</div>
<div>

### Business Benefits
- **Faster deployment:** 90% time reduction
- **Lower risk:** Tested, repeatable
- **Better compliance:** Consistent config
- **Easier maintenance:** Centralized control
- **Cost effective:** Reduced manual effort

</div>
</div>

---

# Ansible Architecture

## Centralized Control

![Ansible Architecture Schema](schemas-ansible-architecture-diagram.drawio.png)

**Single point of control for entire infrastructure**

---

# Official IBM Playbooks

<div class="columns">
<div>

**ILMT Scanner:**
- Install, configure, scan, upload, uninstall

**Source:** ILMT + GitHub

</div>
<div>

**ILS/ILR:**
- kubernetes.core + IBM Licensing Operator

**Docs:** ibm.com/docs/license-metric-tool

</div>
</div>

---

# Deployment Workflow

<div class="columns">
<div>

**1. PREPARE**
- Update inventory
- Configure variables
- Encrypt credentials

**2. DEPLOY**
- Run ILMT playbook
- Run ILS playbook
- Run ILR playbook

</div>
<div>

**3. VERIFY**
- Check scanner status
- Verify ILS pods
- Test ILR connectivity

**4. MONITOR**
- Schedule scans
- Configure reports
- Set up alerting

**Timeline:** 1-2 days

</div>
</div>

---

# 5. Customer Responsibilities

## Key Success Factors

<div class="columns">
<div>

### Operational
- **Inventory Management**
  - Maintain accurate system inventory
  - Update when deploying new software
  
- **Continuous Monitoring**
  - Verify daily scan execution
  - Monitor data collection health
  
- **Change Management**
  - Include license tracking in deployments
  - Update inventory with infrastructure changes

</div>
<div>

### Compliance
- **Report Generation**
  - Weekly reports (minimum monthly)
  - 2-year retention requirement
  
- **Security**
  - Protect credentials and access
  - Implement role-based controls
  
- **Disaster Recovery**
  - Backup license data regularly
  - Include in DR procedures

</div>
</div>

**Bottom Line:** Deployment + Ongoing Operations = Compliance

---

# 6. Scheduling Best Practices

<div class="columns">
<div>

### ILMT Scanner

```bash
# Daily scan
0 2 * * * run_scan.sh

# Weekly upload
0 3 * * 1 upload_results.sh

# Monthly full
0 4 1 * * run_full_scan.sh
```

</div>
<div>

### Best Practices
- Stagger scan times
- Low-usage hours
- Avoid overlaps
- Monitor execution

</div>
</div>

---


# Scheduling Strategy

<div class="columns">
<div>

| Task | Frequency | Time |
|------|-----------|------|
| **ILMT Scan** | Daily | 2:00 AM |
| **ILMT Upload** | Weekly | 3:00 AM |
| **ILR Report** | Weekly | 3:00 AM |

</div>
<div>

| Task | Frequency | Time |
|------|-----------|------|
| **Monthly Report** | Monthly | 4:00 AM |
| **Audit Package** | Quarterly | 5:00 AM |

**Key:** Low-usage hours, avoid overlaps

</div>
</div>

---

# 7. Report Generation & Conservation

## Automated Report Pipeline

![Report Pipeline Schema](schemas-report-pipeline-diagram.drawio.png)

**Note:** Full automation achieved through proper implementation with IBM Expert Labs services

---

# Report Types & Frequency

## Three Report Categories

<div class="columns">
<div>

### Weekly Reports
- ILMT software inventory
- ILMT license usage
- ILS VPC consumption
- ILR consolidated view

</div>
<div>

### Monthly Reports
- Comprehensive license summary
- Trend analysis
- Compliance verification
- Executive dashboard

</div>
</div>

### Quarterly Reports
- Complete audit package
- Historical data compilation
- IBM upload confirmations
- Compliance certification

---

# Report Management

<div class="columns">
<div>

**Storage Options:**
- Google Cloud Storage
- AWS S3
- Azure Blob Storage
- On-premises NAS

**Key Features:**
- Versioning & lifecycle
- Access control
- Audit logging
- Encryption

</div>
<div>

**Retention (IBM Requirement):**
- Weekly: 24 months
- Monthly: 36 months
- Quarterly: 36 months

**Best Practices:**
- Automated generation
- Centralized storage
- Regular backups
- Audit-ready packages

</div>
</div>

---

# Best Practices Summary

<div class="columns">
<div>

### Deployment
✅ Use Ansible automation
✅ Deploy to ALL systems with IBM products/components
✅ Verify deployment periodically

### Operations
✅ Schedule during low-usage hours
✅ Generate reports weekly
✅ Centralized storage

</div>
<div>

### Compliance
✅ Maintain complete inventory
✅ Monitor continuously
✅ Retain reports 2+ years
✅ Quarterly audit packages

</div>
</div>

---


# Support & Resources

## Available Assistance

### IBM Resources
- **Documentation:** https://ibm.com/docs/license-metric-tool
- **IBM Support:** Standard support channels
- **Account Team:** Your IBM representatives

### Official Playbooks
- **ILMT:** Included with ILMT on GitHub
- **ILS/ILR:** Custom playbooks (provided by IBM Expert Labs as service)

---

# Next Steps

<div class="columns">
<div>

### Immediate (This Week)
1. Review deployment approach
2. Assign inventory owner
3. Set up Ansible control
4. Schedule deployment

### Short Term (2 Weeks)
1. Execute deployment
2. Verify components
3. Configure scheduling
4. Set up reporting

</div>
<div>

### Ongoing
1. Maintain inventory
2. Monitor collection
3. Review reports monthly
4. Prepare for audits

### Support Available
- IBM documentation
- Official playbooks
- Solution architect
- IBM account team

</div>
</div>

---

# Questions & Discussion

## Let's Discuss Your Specific Needs

**Topics for Discussion:**
- Deployment timeline and resources
- Integration with existing systems
- Specific compliance requirements
- Training and knowledge transfer
- Ongoing support model

**Contact Information:**
- **Valerio Graziani**
- IBM Senior Solution Architect
- valerio.graziani@it.ibm.com

---

# Thank You

## IBM License Management Solution

**Complete. Automated. Compliant.**

---

**Valerio Graziani**  
IBM Senior Solution Architect  
valerio.graziani@it.ibm.com

**IBM Expert Labs**  
© IBM Corporation 2026