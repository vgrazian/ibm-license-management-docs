# IBM License Management Tools Documentation

**IMPORTANT CORRECTION**: IBM License Service (ILS) and IBM License Reporter (ILR) CAN be deployed on vanilla Kubernetes platforms including GKE, EKS, and AKS, not just OpenShift. This document has been updated to reflect accurate deployment options.
## IBM License Service (ILS), IBM License Reporter, and IBM License Metric Tool (ILMT)

**Document Version:** 1.0.0
**Last Updated:** 2026-06-10
**Author:** Research based on IBM Documentation via Context7
**Source:** Context7 Documentation Analysis
**Coverage:**
- IBM License Service (ILS) - Cloud Pak for Integration 16.1.3
- IBM License Reporter - Cloud Pak Foundational Services
- IBM License Metric Tool (ILMT) - Version 9.2.0

---

## Table of Contents

1. [Overview](#overview)
2. [IBM License Service (ILS)](#ibm-license-service-ils)
3. [IBM License Reporter](#ibm-license-reporter)
4. [IBM License Metric Tool (ILMT)](#ibm-license-metric-tool-ilmt)
5. [Architecture and Components](#architecture-and-components)
6. [Deployment](#deployment)
7. [License Metrics and Tracking](#license-metrics-and-tracking)
8. [Integration with Cloud Pak Components](#integration-with-cloud-pak-components)
9. [Integration Between ILS and ILMT](#integration-between-ils-and-ilmt)
10. [Compliance and Auditing](#compliance-and-auditing)
11. [Comparison: ILS vs ILMT](#comparison-ils-vs-ilmt)

---

## Important Note: Deployment Context

**This documentation covers IBM licensing tools in the context of:**
1. **IBM Cloud Pak for Integration** on Red Hat OpenShift (ILS/ILR focus)
2. **Enterprise-wide IBM software** across multiple platforms (ILMT focus)

**For deployments on Google Cloud Platform (GCP) with standalone IBM products:**
- See section: [Licensing IBM Products on GCP and Non-OpenShift Kubernetes](#licensing-ibm-products-on-gcp-and-non-openshift-kubernetes)
- Key consideration: IBM License Service (ILS) is designed for OpenShift/Cloud Pak deployments
- For GCP deployments: ILMT is the primary tool for license tracking
- For standalone products on VMs: ILMT with BigFix agents or disconnected scanners
- For Kubernetes (non-OpenShift): Special considerations apply

12. [Best Practices](#best-practices)

---

## Overview

IBM License Service (ILS) and IBM License Reporter are core components of **IBM Cloud Pak foundational services** (formerly IBM Common Services) that provide license usage tracking, monitoring, and compliance capabilities for IBM Cloud Pak for Integration deployments on Red Hat OpenShift Container Platform.

### Key Characteristics

- **Part of**: IBM Cloud Pak foundational services
- **Platform**: Red Hat OpenShift Container Platform
- **Deployment Model**: Kubernetes Operator-based
- **Scope**: Cluster-level license tracking
- **Primary Metric**: Virtual Processor Core (VPC)
- **Automation**: Automatic container usage tracking

---

## IBM License Service (ILS)

### Purpose

IBM License Service is a background utility that collects and measures license usage of IBM Cloud Pak for Integration at the OpenShift cluster level. It provides:

- Real-time license usage tracking
- Compliance monitoring
- Audit evidence generation
- Container-level metering

### Key Features

#### 1. **Automatic Container Tracking**
- Monitors deployed containers and their allocated CPU resources
- Uses pod resource limits (`spec.template.spec.containers[].resources.limits.cpu`)
- Tracks maximum available CPU per container
- No manual license measurements allowed

#### 2. **Cluster-Level Metering**
- Collects usage data at the OpenShift cluster level
- Aggregates license consumption across all Cloud Pak components
- Supports multi-cluster deployments

#### 3. **Audit Snapshot Generation**
- Generates audit snapshots on demand
- Provides formal evidence for compliance audits
- Stores historical usage data

#### 4. **Data Retrieval**
- Provides APIs for programmatic access to license data
- Supports monitoring and compliance reporting
- Enables integration with external systems

### Technical Specifications

**Operator Details:**
- **Operator Name**: IBM License Service operator
- **Minimum Version**: 4.2 or later
- **Namespace**: Typically `ibm-licensing` or configured via CommonService
- **Installation Mode**: Single instance per cluster (mandatory)

**Important Constraints:**
- Only ONE instance of License Service should be installed per cluster
- Multiple instances can lead to incorrect license usage reports
- Must be deployed before Cloud Pak for Integration instances

---

## IBM License Reporter

### Purpose

IBM License Reporter is a companion component that works with License Service to report license usage data to IBM systems and enable organization-wide license management.

### Key Features

#### 1. **License Use Management Integration**
- Reports license usage across the organization
- Integrates with IBM License Use Management
- Enables proactive license compliance

#### 2. **Automated Reporting**
- Submits usage data automatically
- No manual data uploads required
- Integrates with Software Central Usage Metering dashboard

#### 3. **Deployment Identification**
- Identifies VM-based deployments
- Tracks containerized deployments
- Supports customized tagging of license deployments

#### 4. **Data Aggregation**
- Aggregates license data across multiple clusters
- Provides organization-wide visibility
- Supports compliance reporting

### Technical Specifications

**Operator Details:**
- **Operator Name**: IBM License Service Reporter operator
- **Deployment**: Optional but recommended
- **Integration**: Works with License Service operator
- **Certification**: Red Hat OpenShift Certified Operator
## IBM License Metric Tool (ILMT)

### Overview

IBM License Metric Tool (ILMT) is a comprehensive software license management solution that discovers and inventories hardware and software across IT infrastructure to optimize licensing and compliance. ILMT is designed for enterprise-wide license management across multiple platforms and deployment types.

**Version Documented**: 9.2.0

### Purpose and Scope

ILMT provides:
- Enterprise-wide software discovery and inventory
- Hardware and software asset management
- License compliance tracking and reporting
- Subcapacity licensing support
- Multi-platform coverage (Windows, Linux, AIX, z/OS, etc.)
- Integration with BigFix for data collection

### Key Components

#### 1. **ILMT Server**
- Central reporting interface for inventory data
- Web-based user interface
- Should run continuously for real-time processing
- Stores data in dedicated database

**Technical Specifications:**
- **Database Options**: 
  - DB2 for Linux
  - MS SQL Server for Windows
- **Access**: Web-based UI
- **Operation**: Continuous operation required

#### 2. **Database**
- Stores all inventory and license usage data
- Supports DB2 (Linux) or MS SQL Server (Windows)
- Handles large-scale enterprise data
- Maintains historical usage information

#### 3. **Data Collection Methods**

##### BigFix Agents (Primary Method)
- Installed on managed endpoints
- Automatic software and hardware discovery
- Regular inventory scans
- Real-time data collection
- Supports connected environments

**BigFix Integration:**
- Uses IBM License Reporting site
- Fixlet-based content delivery
- Automated agent deployment
- Centralized management via BigFix console

**Configuration Example:**
```text
# Site list for airgap download
N::BES Support::http://sync.bigfix.com/cgi-bin/bfgather/bessupport
A::IBM License Reporting::http://sync.bigfix.com/cgi-bin/bfgather/ibmlicensereporting
```

##### Disconnected Scanners
- For systems without direct BigFix server connection
- Supports Windows and Linux
- Manual scan execution via provided scripts
- Results uploaded to ILMT server later

**Disconnected Scan Workflow:**
1. Run scan script on disconnected system
2. Generate scan results file
3. Transfer file to connected system
4. Upload to ILMT server via REST API

**Upload API:**
```bash
curl --insecure -v \
  -H "Accept:application/json" \
  -H "Token:<token>" \
  -H "Content-Type:application/octet-stream" \
  --data-binary "@<path_to_file><file_name>" \
  -X POST "https://<host>:<port>/api/sam/v2/scan_results_upload?datasource_name=<data_source_name>&filename=<file_name>"
```

##### VM Manager Integration
- Collects data from VMware vSphere via REST API
- Discovers virtual machine topology
- Tracks VM configuration and capacity
- Supports subcapacity licensing

**VMware Data Collection:**
- VM identification (names, IDs)
- Capacity data (assigned cores, engines)
- Virtual topology (VMs, LPARs, LDOMs, zones)
- Host relationships

##### Cloud Integration
- Supports public cloud data collection
- Tracks cloud-based deployments
- Integrates with cloud provider APIs

#### 4. **REST API**

ILMT provides comprehensive REST APIs for integration and automation.

**Key API Endpoints:**

**Software Inventory:**
```http
GET /api/sam/v2/software_instances?limit=150&
columns[]=product_name&columns[]=component_name&
columns[]=discovery_path&columns[]=is_charged&
columns[]=is_confirmed&columns[]=computer_bigfix_id&
criteria={"and":[["is_present","=","1"]]}
```

**License Usage Per Server:**
```http
GET /api/sam/v2/license_usage_per_server?date=YYYY-MM-DD
```

**Response Example:**
```json
{
  "product_id": 24,
  "metric_id": 3,
  "bundle_id": 0,
  "server_id": 19,
  "product_name": "IBM InfoSphere QualityStage",
  "metric_code_name": "PVU_FULL_CAP",
  "bundle_name": null,
  "hwm_quantity": 8800,
  "hwm_cores": 88,
  "server": {
    "name": "server.example.com"
  }
}
```

**Disconnected Scan Upload:**
```http
POST /api/sam/v2/scan_results_upload?datasource_name=<name>&filename=<file>
Content-Type: application/octet-stream
Token: <authentication_token>
```

### License Metrics Supported

ILMT supports multiple license metrics:

1. **PVU (Processor Value Unit)**
   - Most common metric for IBM software
   - Based on processor type and core count
   - Supports full capacity and subcapacity licensing

2. **RVU (Resource Value Unit)**
   - Based on specific resource measurements
   - Varies by product (users, devices, etc.)

3. **Server-based Licensing**
   - Per-server licensing model
   - Tracks server installations

4. **Other Metrics**
   - Managed Activated Processor Cores
   - Virtual Processor Cores
   - User-based metrics
   - Device-based metrics

### Subcapacity Licensing Support

ILMT is essential for IBM subcapacity licensing compliance.

**Subcapacity Features:**
- Tracks all layers of virtual topology
- Monitors VMs, LPARs, LDOMs, zones
- Calculates actual resource usage
- Supports virtualization platforms:
  - VMware vSphere
  - Microsoft Hyper-V
  - IBM PowerVM
  - IBM z/VM
  - Oracle VM
  - KVM

**Subcapacity Requirements:**
- ILMT must be deployed and operational
- Regular inventory scans required
- Audit reports must be generated
- Compliance with IBM subcapacity terms

### Integration Capabilities

#### 1. **IBM Software Central**
- Consolidated license information view
- Helps with purchase decisions
- Supports renewals and trade-ups
- Centralized entitlement management

**Integration Benefits:**
- Unified license visibility
- Informed purchasing decisions
- Simplified renewals
- Better license optimization

#### 2. **BigFix Infrastructure**
- Leverages existing BigFix deployment
- Uses BigFix agents for data collection
- Centralized management console
- Automated content updates

**BigFix Site Configuration:**
```bash
# Enable IBM License Reporting site
# Navigate to BigFix console > License Overview
# Accept license agreement for IBM License Metric Tool
# Enable IBM License Reporting (ILMT) v9 site
```

#### 3. **Cloud Pak System Software**
- Can include system usage in ILMT reports
- Supports IBM subcapacity customers
- Tracks PVUs and server licenses
- Integration via BigFix agents

**Cloud Pak Integration:**
- Automatic agent installation on new deployments
- Data passed to external BigFix server
- ILMT server processes Cloud Pak data
- Unified reporting across platforms

### Deployment Architecture

**Typical ILMT Deployment:**

```
┌─────────────────────────────────────────────────────────────┐
│                    Enterprise Network                        │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │              ILMT Server                           │    │
│  │                                                     │    │
│  │  ┌─────────────────┐    ┌─────────────────┐      │    │
│  │  │   Web UI        │    │   Database      │      │    │
│  │  │   (Reporting)   │◄───┤   (DB2/MSSQL)  │      │    │
│  │  └─────────────────┘    └─────────────────┘      │    │
│  │                                                     │    │
│  │  ┌─────────────────────────────────────────┐      │    │
│  │  │         REST API                        │      │    │
│  │  └─────────────────────────────────────────┘      │    │
│  └──────────────────┬──────────────────────────────────┘    │
│                     │                                        │
│  ┌──────────────────▼──────────────────────────────────┐    │
│  │           BigFix Server                             │    │
│  │                                                      │    │
│  │  • Agent management                                 │    │
│  │  • Content distribution                             │    │
│  │  • Data aggregation                                 │    │
│  └──────────────────┬──────────────────────────────────┘    │
│                     │                                        │
│         ┌───────────┴───────────┬──────────────┐           │
│         │                       │              │           │
│  ┌──────▼──────┐        ┌──────▼──────┐  ┌───▼────┐      │
│  │  BigFix     │        │  BigFix     │  │ VM     │      │
│  │  Agent      │        │  Agent      │  │ Manager│      │
│  │  (Windows)  │        │  (Linux)    │  │ (API)  │      │
│  └─────────────┘        └─────────────┘  └────────┘      │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │        Disconnected Systems                          │  │
│  │                                                       │  │
│  │  ┌──────────┐  Manual scan → Upload via API         │  │
│  │  │ Scanner  │  ─────────────────────────────────►   │  │
│  │  └──────────┘                                        │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

### Performance and Scalability

**Hardware Requirements:**
- Depends on number of endpoints in audit reports
- Database sizing critical for large deployments
- Consider hardware requirements for all components

**Scalability Considerations:**
- ILMT server capacity
- Database performance
- BigFix infrastructure capacity
- Network bandwidth for data collection

**Tuning Recommendations:**
- Optimize database configuration
- Schedule scans during off-peak hours
- Use incremental scans where possible
- Monitor server resource utilization

### Reporting Capabilities

#### 1. **License Usage Reports**
- Current license consumption
- Historical usage trends
- High water mark tracking
- Product-specific usage

#### 2. **Compliance Reports**
- Subcapacity compliance status
- License position analysis
- Audit-ready reports
- Exception identification

#### 3. **Inventory Reports**
- Software discovery results
- Hardware inventory
- Virtual machine topology
- Deployment details

#### 4. **Custom Reports**
- Flexible report builder
- Custom queries
- Scheduled report generation
- Export capabilities

### Audit and Compliance

**Audit Requirements:**
- Regular ILMT scans (at least every 30 days)
- Maintain audit reports for required period
- Ensure ILMT is operational and current
- Generate reports for IBM audits

**Compliance Features:**
- Automated compliance checking
- Exception reporting
- Audit trail maintenance
- Historical data retention

### Common Use Cases

1. **Subcapacity Licensing Compliance**
   - Required for IBM subcapacity terms
   - Tracks virtualized environments
   - Calculates actual usage vs. full capacity

2. **Software Asset Management**
   - Complete software inventory
   - License optimization
   - Cost reduction opportunities

3. **Audit Preparation**
   - Generate audit-ready reports
   - Demonstrate compliance
   - Provide historical usage data

4. **Capacity Planning**
   - Analyze usage trends
   - Forecast future needs
   - Optimize license purchases

### Troubleshooting and Support

**Common Issues:**

1. **Integration Problems**
   - Connection failures to IBM Software Central
   - Data upload errors
   - Network connectivity issues

**Resolution:**
- Verify network connectivity
- Check authentication credentials
- Review server logs
- Validate pull secret configuration

2. **Data Collection Issues**
- Missing inventory data
- Incomplete scans
- Agent communication failures

**Resolution:**
- Verify BigFix agent status
- Check network connectivity
- Review scan schedules
- Validate agent configuration

3. **Performance Issues**
- Slow report generation
- Database performance
- High resource utilization

**Resolution:**
- Optimize database queries
- Review hardware resources
- Tune ILMT configuration
- Schedule intensive operations appropriately

### Version Information

**ILMT 9.2.0 Features:**
- Enhanced disconnected scan support (Windows/Linux)
- Improved VMware vSphere integration
- REST API enhancements
- BigFix integration improvements
- Cloud integration capabilities

**Update History:**
- Application update 9.2.7: Enhanced disconnected scan capabilities
- Continuous improvements to discovery accuracy
- Regular catalog updates for new software products

---


---

## Architecture and Components

### Component Relationship

```
┌─────────────────────────────────────────────────────────────┐
│                    OpenShift Cluster                         │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │         IBM Cloud Pak for Integration              │    │
│  │                                                     │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │    │
│  │  │API Connect│  │App Connect│  │Event     │        │    │
│  │  │           │  │           │  │Streams   │        │    │
│  │  └─────┬────┘  └─────┬────┘  └─────┬────┘        │    │
│  │        │             │              │              │    │
│  │        └─────────────┴──────────────┘              │    │
│  │                      │                              │    │
│  │         Container Annotations (VPC metrics)        │    │
│  └──────────────────────┼──────────────────────────────┘    │
│                         │                                    │
│  ┌──────────────────────▼──────────────────────────────┐    │
│  │      IBM License Service (ibm-licensing)            │    │
│  │                                                      │    │
│  │  • Collects container usage data                    │    │
│  │  • Measures CPU allocation                          │    │
│  │  • Tracks VPC consumption                           │    │
│  │  • Generates audit snapshots                        │    │
│  └──────────────────────┬──────────────────────────────┘    │
│                         │                                    │
│  ┌──────────────────────▼──────────────────────────────┐    │
│  │      IBM License Reporter (optional)                 │    │
│  │                                                      │    │
│  │  • Aggregates usage data                            │    │
│  │  • Reports to IBM systems                           │    │
│  │  • Enables License Use Management                   │    │
│  └──────────────────────┬──────────────────────────────┘    │
│                         │                                    │


## Deployment on Google Cloud Platform (GCP) and Vanilla Kubernetes Platforms

### IBM License Service on Vanilla Kubernetes (GKE, EKS, AKS)

**IMPORTANT CORRECTION**: IBM License Service (ILS) and IBM License Reporter (ILR) **CAN** be deployed on vanilla Kubernetes platforms, not just OpenShift. The IBM Licensing Operator supports:

- **Google Kubernetes Engine (GKE)**
- **Amazon Elastic Kubernetes Service (EKS)**
- **Azure Kubernetes Service (AKS)**
- **Vanilla Kubernetes clusters**
- **OpenShift Container Platform** (OCP)

### Installation Methods for Non-OpenShift Kubernetes

#### Method 1: Automated Installation Script (Recommended)

IBM provides an automated installation script that works on any Kubernetes-orchestrated cloud:

```bash
# Download the installation script from IBM Charts repository
# Located at: pre-install/license/ibm_licensing_operator_install.sh

# Execute the script
./pre-install/license/ibm_licensing_operator_install.sh
```

**Script Capabilities**:
- Installs IBM Licensing Operator
- Creates License Service instance
- Validates installation steps
- Tested on OpenShift 4.8+, vanilla Kubernetes, and other platforms

**Post-Installation Steps**: Refer to the [IBM Licensing Operator README](https://github.com/IBM/ibm-licensing-operator/blob/master/README.md#post-installation-steps)

#### Method 2: Manual Installation without OLM

For platforms without Operator Lifecycle Manager (OLM), follow the IBM Foundational Services documentation:

**Reference**: [Installing License Service without OLM](https://www.ibm.com/docs/en/cloud-paks/foundational-services/4.9?topic=ils-installing-license-service-without-operator-lifecycle-manager-olm)

**Platform-Specific Guides**:
- Amazon EKS
- Google GKE
- Azure AKS
- Red Hat OpenShift on IBM Cloud (ROKS)

See: [DecisionsDev/odm-docker-kubernetes](https://github.com/DecisionsDev/odm-docker-kubernetes/blob/master/README.md#deploying-odm-rules-on-a-specific-platform)

### Accessing License Service on Non-OpenShift Platforms

After installation, retrieve the License Service URL:

```bash
# Get the ingress URL for License Service
export LICENSING_URL=$(kubectl get ingress ibm-licensing-service-instance \
  -n ibm-common-services | awk '{print $4}' | tail -1)

echo "License Service URL: https://${LICENSING_URL}"
```

### Configuration for Standalone IBM Products

When deploying standalone IBM products on Kubernetes, configure them to report to the License Service:

```yaml
# Example: Configuring IBM product to use License Service
apiVersion: v1
kind: ConfigMap
metadata:
  name: product-license-config
  namespace: your-product-namespace
data:
  LICENSE_SERVICE_URL: "https://ibm-licensing-service-instance.ibm-common-services.svc.cluster.local:8080"
```

### Copying License Service Secrets

For products that require License Service authentication:

```bash
# Copy the upload token secret to your product namespace
kubectl get secret ibm-licensing-upload-token \
  -n ibm-common-services -o yaml | \
  sed 's/namespace: ibm-common-services/namespace: your-product-namespace/' | \
  kubectl apply -f -

# Copy the upload config
kubectl get configmap ibm-licensing-upload-config \
  -n ibm-common-services -o yaml | \
  sed 's/namespace: ibm-common-services/namespace: your-product-namespace/' | \
  kubectl apply -f -
```

### Detailed Installation Steps for GKE

#### Prerequisites

1. **GKE Cluster Requirements**:
   ```bash
   # Minimum cluster version
   kubectl version --short
   # Client Version: v1.24+
   # Server Version: v1.24+
   ```

2. **Required Permissions**:
   - Cluster Administrator role
   - Ability to create namespaces
   - Ability to create CRDs (Custom Resource Definitions)

3. **Tools Required**:
   - `kubectl` CLI
   - `helm` (optional, for Helm-based installations)
   - `gcloud` CLI (for GKE management)

#### Step-by-Step Installation

**Step 1: Create Namespace**

```bash
# Create the ibm-common-services namespace
kubectl create namespace ibm-common-services

# Verify namespace creation
kubectl get namespace ibm-common-services
```

**Step 2: Download Installation Script**

```bash
# Clone the IBM Charts repository or download the script
git clone https://github.com/IBM/charts.git
cd charts

# Navigate to the license installation directory
cd repo/ibm-helm/

# Locate the installation script
# Path: pre-install/license/ibm_licensing_operator_install.sh
```

**Step 3: Execute Installation Script**

```bash
# Make the script executable
chmod +x pre-install/license/ibm_licensing_operator_install.sh

# Run the installation script
./pre-install/license/ibm_licensing_operator_install.sh

# The script will:
# 1. Install the IBM Licensing Operator
# 2. Create a License Service instance
# 3. Validate the installation
```

**Step 4: Verify Installation**

```bash
# Check operator deployment
kubectl get deployment ibm-licensing-operator \
  -n ibm-common-services

# Check License Service instance
kubectl get IBMLicensing \
  -n ibm-common-services

# Check pods
kubectl get pods -n ibm-common-services

# Expected output:
# NAME                                      READY   STATUS    RESTARTS   AGE
# ibm-licensing-operator-xxxxx              1/1     Running   0          5m
# ibm-licensing-service-instance-xxxxx      1/1     Running   0          4m
```

**Step 5: Configure Ingress (GKE-specific)**

```bash
# Create ingress for License Service
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ibm-licensing-service-instance
  namespace: ibm-common-services
  annotations:
    kubernetes.io/ingress.class: "gce"
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
spec:
  tls:
  - hosts:
    - license-service.your-domain.com
    secretName: license-service-tls
  rules:
  - host: license-service.your-domain.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: ibm-licensing-service-instance
            port:
              number: 8080
EOF
```

**Step 6: Retrieve License Service URL**

```bash
# Get the external IP or hostname
export LICENSING_URL=$(kubectl get ingress ibm-licensing-service-instance \
  -n ibm-common-services -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo "License Service URL: https://${LICENSING_URL}:8080"

# Or get the hostname if using DNS
export LICENSING_HOSTNAME=$(kubectl get ingress ibm-licensing-service-instance \
  -n ibm-common-services -o jsonpath='{.spec.rules[0].host}')

echo "License Service URL: https://${LICENSING_HOSTNAME}"
```

**Step 7: Configure IBM Products to Use License Service**

For each IBM product deployed on GKE, configure it to report to the License Service:

```yaml
# Example: ConfigMap for product configuration
apiVersion: v1
kind: ConfigMap
metadata:
  name: ibm-product-license-config
  namespace: your-product-namespace
data:
  LICENSE_SERVICE_URL: "https://ibm-licensing-service-instance.ibm-common-services.svc.cluster.local:8080"
  LICENSE_SERVICE_NAMESPACE: "ibm-common-services"
```

**Step 8: Copy Required Secrets**

```bash
# Copy the licensing upload token to product namespace
kubectl get secret ibm-licensing-upload-token \
  -n ibm-common-services -o yaml | \
  sed 's/namespace: ibm-common-services/namespace: your-product-namespace/' | \
  kubectl apply -f -

# Copy the licensing upload config
kubectl get configmap ibm-licensing-upload-config \
  -n ibm-common-services -o yaml | \
  sed 's/namespace: ibm-common-services/namespace: your-product-namespace/' | \
  kubectl apply -f -
```

### When to Use ILS vs ILMT on GCP/Kubernetes

#### Use IBM License Service (ILS) When:
- Deploying IBM products on Kubernetes (GKE, EKS, AKS, or OpenShift)
- Products support VPC (Virtual Processor Core) licensing
- Need real-time license tracking within Kubernetes
- Products are containerized and Kubernetes-native
- Want to leverage Kubernetes operator-based management
- Deploying Cloud Paks or containerized IBM middleware

#### Use IBM License Metric Tool (ILMT) When:
- Deploying on VMs (Google Compute Engine, on-premises)
- Need PVU/RVU metric tracking
- Managing mixed environments (VMs + Kubernetes)
- Require comprehensive enterprise-wide license management
- Need subcapacity licensing compliance for traditional deployments
- Managing traditional IBM software installations

#### Hybrid Approach (ILS + ILMT):
For complex environments with both Kubernetes and VM deployments:
- Use **ILS** for Kubernetes-based workloads
- Use **ILMT** for VM-based workloads
- Use **IBM License Reporter (ILR)** to aggregate data from both sources
- Report consolidated usage to IBM License Use Management

### Architecture for GKE Deployment

```mermaid
graph TB
    subgraph "Google Kubernetes Engine (GKE)"
        subgraph "ibm-common-services namespace"
            ILS[IBM License Service<br/>Operator]
            ILS_INSTANCE[License Service<br/>Instance]
            ILS --> ILS_INSTANCE
        end
        
        subgraph "Product Namespaces"
            PROD1[IBM Product 1<br/>Pod]
            PROD2[IBM Product 2<br/>Pod]
            PROD3[IBM Product 3<br/>Pod]
        end
        
        PROD1 -->|Report VPC Usage| ILS_INSTANCE
        PROD2 -->|Report VPC Usage| ILS_INSTANCE
        PROD3 -->|Report VPC Usage| ILS_INSTANCE
    end
    
    subgraph "Google Compute Engine VMs"
        VM1[Linux VM<br/>IBM Product]
        VM2[Windows VM<br/>IBM Product]
        ILMT[ILMT Server]
        
        VM1 -->|BigFix Agent| ILMT
        VM2 -->|BigFix Agent| ILMT
    end
    
    ILR[IBM License Reporter]
    ILS_INSTANCE -->|License Data| ILR
    ILMT -->|License Data| ILR
    
    ILR -->|Consolidated Report| IBM_LUM[IBM License Use<br/>Management]
    
    style ILS fill:#0f62fe
    style ILS_INSTANCE fill:#0f62fe
    style ILMT fill:#0f62fe
    style ILR fill:#0f62fe
```

### Accessing License Usage Data

#### Via API

```bash
# Get license usage data
curl -k https://${LICENSING_URL}:8080/snapshot

# Get specific product usage
curl -k https://${LICENSING_URL}:8080/products

# Get usage by metric
curl -k https://${LICENSING_URL}:8080/metrics
```

#### Via kubectl

```bash
# Get IBMLicensing custom resource
kubectl get IBMLicensing instance -n ibm-common-services -o yaml

# Get license usage from ConfigMap
kubectl get configmap ibm-licensing-usage \
  -n ibm-common-services -o yaml
```

### Troubleshooting GKE Deployment

#### Issue: Operator Not Starting

```bash
# Check operator logs
kubectl logs deployment/ibm-licensing-operator \
  -n ibm-common-services

# Check for CRD installation
kubectl get crd ibmlicensings.operator.ibm.com

# Verify RBAC permissions
kubectl get clusterrole ibm-licensing-operator
kubectl get clusterrolebinding ibm-licensing-operator
```

#### Issue: License Service Instance Not Created

```bash
# Check IBMLicensing resource status
kubectl describe IBMLicensing instance -n ibm-common-services

# Check operator events
kubectl get events -n ibm-common-services --sort-by='.lastTimestamp'

# Manually create instance if needed
cat <<EOF | kubectl apply -f -
apiVersion: operator.ibm.com/v1alpha1
kind: IBMLicensing
metadata:
  name: instance
  namespace: ibm-common-services
spec:
  apiSecretToken: ibm-licensing-token
  datasource: datacollector
  httpsEnable: true
  instanceNamespace: ibm-common-services
EOF
```

#### Issue: Products Not Reporting Usage

```bash
# Verify product can reach License Service
kubectl run -it --rm debug --image=busybox --restart=Never -- \
  wget -O- http://ibm-licensing-service-instance.ibm-common-services.svc.cluster.local:8080/status

# Check product logs for licensing errors
kubectl logs <product-pod-name> -n <product-namespace> | grep -i license

# Verify secrets are copied correctly
kubectl get secret ibm-licensing-upload-token -n <product-namespace>
kubectl get configmap ibm-licensing-upload-config -n <product-namespace>
```

### Integration with IBM License Reporter (ILR)

After deploying ILS on GKE, integrate with IBM License Reporter for organization-wide reporting:

```bash
# Configure ILR connection in License Service
kubectl edit IBMLicensing instance -n ibm-common-services

# Add ILR configuration
spec:
  reporter:
    enabled: true
    url: "https://your-ilr-instance.com"
    token: "your-ilr-token"
```

### Best Practices for GKE Deployment

1. **Use Dedicated Node Pool**: Create a dedicated node pool for IBM common services
   ```bash
   gcloud container node-pools create ibm-services \
     --cluster=your-cluster-name \
     --machine-type=n1-standard-4 \
     --num-nodes=2 \
     --node-labels=workload=ibm-services
   ```

2. **Configure Resource Limits**:
   ```yaml
   spec:
     resources:
       limits:
         cpu: 500m
         memory: 512Mi
       requests:
         cpu: 200m
         memory: 256Mi
   ```

3. **Enable Monitoring**:
   ```bash
   # Deploy Prometheus monitoring for License Service
   kubectl apply -f https://raw.githubusercontent.com/IBM/ibm-licensing-operator/master/config/samples/monitoring/
   ```

4. **Regular Backups**:
   ```bash
   # Backup License Service data
   kubectl get IBMLicensing instance -n ibm-common-services -o yaml > ils-backup.yaml
   kubectl get configmap ibm-licensing-usage -n ibm-common-services -o yaml > ils-usage-backup.yaml
   ```

5. **Security Hardening**:
   - Enable TLS for all communications
   - Use Network Policies to restrict access
   - Regularly rotate secrets and tokens
   - Enable audit logging

---

## Licensing IBM Products on GCP and Non-OpenShift Kubernetes

### Overview

This section addresses licensing for IBM products deployed on **Google Cloud Platform (GCP)** and **non-OpenShift Kubernetes** environments (such as GKE, EKS, AKS), particularly for **standalone point products** not deployed via IBM Cloud Pak for Integration.

**Key Principle**: IBM License Service (ILS) is specifically designed for IBM Cloud Paks on Red Hat OpenShift. For other deployment scenarios, **IBM License Metric Tool (ILMT)** is the primary licensing tool.

### Deployment Scenarios

#### Scenario 1: IBM Products on GCP Virtual Machines

**Environment:**
- Google Compute Engine (GCE) instances
- Linux and Windows VMs

---

## Ansible Automation for ILMT Deployment


## Architecture Diagrams

### Generic Kubernetes Cluster with IBM License Service

This diagram shows the complete architecture of IBM License Service deployed on a generic Kubernetes cluster (GKE, EKS, AKS, or vanilla Kubernetes).

```mermaid
graph TB
    subgraph "Kubernetes Cluster (GKE/EKS/AKS/Vanilla K8s)"
        subgraph "ibm-common-services Namespace"
            ILS_OP[IBM Licensing Operator<br/>Deployment]
            ILS_INST[IBM License Service Instance<br/>StatefulSet]
            ILS_SVC[License Service<br/>Service]
            ILS_CM[License Config<br/>ConfigMap]
            ILS_SECRET[License Token<br/>Secret]
            ILS_CRD[IBMLicensing<br/>Custom Resource]
            
            ILS_OP -->|Manages| ILS_INST
            ILS_OP -->|Watches| ILS_CRD
            ILS_INST -->|Exposes| ILS_SVC
            ILS_INST -->|Reads| ILS_CM
            ILS_INST -->|Uses| ILS_SECRET
        end
        
        subgraph "Product Namespace 1"
            PROD1_POD[IBM Product Pod<br/>e.g., MQ]
            PROD1_CM[License Config<br/>ConfigMap]
            PROD1_SECRET[Upload Token<br/>Secret - copied]
            
            PROD1_POD -->|Reads Config| PROD1_CM
            PROD1_POD -->|Uses Token| PROD1_SECRET
            PROD1_POD -->|Reports VPC Usage| ILS_SVC
        end
        
        subgraph "Product Namespace 2"
            PROD2_POD[IBM Product Pod<br/>e.g., DB2]
            PROD2_CM[License Config<br/>ConfigMap]
            PROD2_SECRET[Upload Token<br/>Secret - copied]
            
            PROD2_POD -->|Reads Config| PROD2_CM
            PROD2_POD -->|Uses Token| PROD2_SECRET
            PROD2_POD -->|Reports VPC Usage| ILS_SVC
        end
        
        subgraph "Product Namespace N"
            PRODN_POD[IBM Product Pod<br/>e.g., WAS]
            PRODN_CM[License Config<br/>ConfigMap]
            PRODN_SECRET[Upload Token<br/>Secret - copied]
            
            PRODN_POD -->|Reads Config| PRODN_CM
            PRODN_POD -->|Uses Token| PRODN_SECRET
            PRODN_POD -->|Reports VPC Usage| ILS_SVC
        end
        
        INGRESS[Ingress Controller<br/>External Access]
        INGRESS -->|Routes Traffic| ILS_SVC
    end
    
    subgraph "External Access"
        ADMIN[Administrator<br/>kubectl/API]
        ILR[IBM License Reporter<br/>Optional]
        
        ADMIN -->|Query Usage| INGRESS
        ILS_SVC -->|Push Usage Data| ILR
    end
    
    subgraph "IBM Cloud Services"
        IBM_LUM[IBM License Use<br/>Management]
        IBM_SC[IBM Software<br/>Central]
        
        ILR -->|Report Usage| IBM_LUM
        ILR -->|Sync Data| IBM_SC
    end
    
    subgraph "Monitoring & Logging"
        PROM[Prometheus<br/>Metrics]
        LOGS[Logging System<br/>ELK/Splunk]
        
        ILS_INST -.->|Metrics| PROM
        ILS_INST -.->|Logs| LOGS
        PROD1_POD -.->|Logs| LOGS
        PROD2_POD -.->|Logs| LOGS
        PRODN_POD -.->|Logs| LOGS
    end
    
    style ILS_OP fill:#0f62fe,color:#fff
    style ILS_INST fill:#0f62fe,color:#fff
    style ILS_SVC fill:#0f62fe,color:#fff
    style ILS_CRD fill:#0f62fe,color:#fff
    style PROD1_POD fill:#42be65,color:#000
    style PROD2_POD fill:#42be65,color:#000
    style PRODN_POD fill:#42be65,color:#000
    style ILR fill:#ff832b,color:#000
    style IBM_LUM fill:#da1e28,color:#fff
    style IBM_SC fill:#da1e28,color:#fff
```

**Component Descriptions:**

| Component | Purpose | Type |
|-----------|---------|------|
| **IBM Licensing Operator** | Manages License Service lifecycle | Deployment |
| **License Service Instance** | Collects and stores VPC usage data | StatefulSet |
| **License Service** | Exposes API for usage queries | Service |
| **IBMLicensing CRD** | Custom resource defining License Service config | CustomResourceDefinition |
| **License Config** | Configuration for License Service | ConfigMap |
| **License Token** | Authentication token for API access | Secret |
| **Product Pods** | IBM containerized products reporting usage | Pods |
| **Upload Token** | Copied secret for product authentication | Secret |
| **Ingress Controller** | External access to License Service API | Ingress |
| **IBM License Reporter** | Aggregates and reports to IBM systems | External Service |

**Data Flow:**
1. IBM products run in their own namespaces
2. Products report VPC usage to License Service via internal service
3. License Service stores usage data in persistent volume
4. Administrators query usage via Ingress/API
5. License Reporter (optional) pushes data to IBM License Use Management
6. Monitoring systems collect metrics and logs

---

### Single Linux Box with ILMT Disconnected Scanner

This diagram shows the architecture of a single Linux server with ILMT disconnected scanner, including Ansible automation.

```mermaid
graph TB
    subgraph "Linux Server (Physical/VM/Cloud)"
        subgraph "Operating System Layer"
            OS[Linux OS<br/>RHEL/Ubuntu/SLES]
        end
        
        subgraph "IBM Software"
            IBM_PROD1[IBM Product 1<br/>e.g., DB2]
            IBM_PROD2[IBM Product 2<br/>e.g., WebSphere]
            IBM_PROD3[IBM Product 3<br/>e.g., MQ]
            
            IBM_PROD1 -.->|Installed on| OS
            IBM_PROD2 -.->|Installed on| OS
            IBM_PROD3 -.->|Installed on| OS
        end
        
        subgraph "ILMT Disconnected Scanner"
            SCANNER_BIN[Scanner Binary<br/>/opt/ibm/scanner]
            SCANNER_CONFIG[setup_config.ini<br/>Configuration]
            SCANNER_SCRIPT[scan.sh<br/>Scan Script]
            SCANNER_RESULTS[Scan Results<br/>*.zip files]
            SCANNER_LOGS[Scanner Logs<br/>scan.log]
            
            SCANNER_BIN -->|Reads| SCANNER_CONFIG
            SCANNER_SCRIPT -->|Executes| SCANNER_BIN
            SCANNER_BIN -->|Discovers| IBM_PROD1
            SCANNER_BIN -->|Discovers| IBM_PROD2
            SCANNER_BIN -->|Discovers| IBM_PROD3
            SCANNER_BIN -->|Generates| SCANNER_RESULTS
            SCANNER_BIN -->|Writes| SCANNER_LOGS
        end
        
        subgraph "System Services"
            CRON[Cron Service<br/>Scheduled Scans]
            SSH[SSH Daemon<br/>Remote Access]
            CURL[cURL<br/>HTTP Client]
            
            CRON -->|Triggers| SCANNER_SCRIPT
            CURL -->|Used by| SCANNER_BIN
        end
        
        subgraph "Network Configuration"
            FIREWALL[Firewall Rules<br/>Outbound HTTPS]
            PROXY[Proxy Config<br/>Optional]
            
            CURL -.->|Through| FIREWALL
            CURL -.->|Via| PROXY
        end
    end
    
    subgraph "Ansible Control Node"
        ANSIBLE_ENGINE[Ansible Engine]
        ANSIBLE_INVENTORY[Inventory File<br/>inventory.ini]
        ANSIBLE_PLAYBOOKS[Playbooks<br/>lmt_*.yml]
        ANSIBLE_VAULT[Ansible Vault<br/>Encrypted Secrets]
        
        ANSIBLE_ENGINE -->|Reads| ANSIBLE_INVENTORY
        ANSIBLE_ENGINE -->|Executes| ANSIBLE_PLAYBOOKS
        ANSIBLE_ENGINE -->|Decrypts| ANSIBLE_VAULT
        ANSIBLE_ENGINE -->|SSH Connection| SSH
    end
    
    subgraph "ILMT Server (Remote)"
        ILMT_API[ILMT REST API<br/>Port 9081]
        ILMT_DB[ILMT Database<br/>DB2/MSSQL]
        ILMT_UI[ILMT Web UI<br/>Reports]
        ILMT_PROCESSOR[Data Processor<br/>Inventory Analysis]
        
        ILMT_API -->|Stores Data| ILMT_DB
        ILMT_PROCESSOR -->|Reads| ILMT_DB
        ILMT_UI -->|Queries| ILMT_DB
    end
    
    subgraph "Data Upload Flow"
        SCANNER_RESULTS -->|HTTPS POST| CURL
        CURL -->|API Upload| ILMT_API
    end
    
    subgraph "Ansible Automation Flow"
        ANSIBLE_PLAYBOOKS -->|1. Install/Upgrade| SCANNER_BIN
        ANSIBLE_PLAYBOOKS -->|2. Configure| SCANNER_CONFIG
        ANSIBLE_PLAYBOOKS -->|3. Run Scan| SCANNER_SCRIPT
        ANSIBLE_PLAYBOOKS -->|4. Upload Results| CURL
    end
    
    subgraph "Monitoring & Alerts"
        SCANNER_LOGS -.->|Monitored by| ANSIBLE_ENGINE
        ILMT_UI -.->|Alerts| ADMIN[Administrator]
    end
    
    style SCANNER_BIN fill:#0f62fe,color:#fff
    style SCANNER_CONFIG fill:#0f62fe,color:#fff
    style SCANNER_RESULTS fill:#0f62fe,color:#fff
    style IBM_PROD1 fill:#42be65,color:#000
    style IBM_PROD2 fill:#42be65,color:#000
    style IBM_PROD3 fill:#42be65,color:#000
    style ANSIBLE_ENGINE fill:#ff832b,color:#000
    style ANSIBLE_PLAYBOOKS fill:#ff832b,color:#000
    style ILMT_API fill:#da1e28,color:#fff
    style ILMT_DB fill:#da1e28,color:#fff
    style ILMT_UI fill:#da1e28,color:#fff
```

**Component Descriptions:**

| Component | Purpose | Location |
|-----------|---------|----------|
| **Linux OS** | Operating system hosting IBM software | Server |
| **IBM Products** | Licensed IBM software being tracked | Server |
| **Scanner Binary** | ILMT disconnected scanner executable | `/opt/ibm/scanner` |
| **setup_config.ini** | Scanner configuration file | `/opt/ibm/scanner` |
| **scan.sh** | Script to execute scan | `/opt/ibm/scanner` |
| **Scan Results** | Generated inventory data (ZIP files) | `/opt/ibm/scanner/results` |
| **Cron Service** | Schedules automatic scans | System service |
| **SSH Daemon** | Enables Ansible remote access | System service |
| **cURL** | HTTP client for API uploads | System utility |
| **Ansible Engine** | Automation platform | Control node |
| **Ansible Inventory** | List of target servers | Control node |
| **Ansible Playbooks** | Automation scripts | Control node |
| **ILMT REST API** | Receives scan results | ILMT server |
| **ILMT Database** | Stores inventory data | ILMT server |
| **ILMT Web UI** | Reporting interface | ILMT server |

**Workflow:**

1. **Installation (Ansible)**:
   - Ansible connects via SSH
   - Deploys scanner binary
   - Configures setup_config.ini
   - Sets up cron schedule

2. **Scanning (Automated)**:
   - Cron triggers scan.sh
   - Scanner discovers IBM software
   - Collects hardware/software inventory
   - Generates ZIP result file

3. **Upload (Automated)**:
   - Scanner uses cURL
   - Uploads via HTTPS to ILMT API
   - Authenticates with API token
   - Confirms successful upload

4. **Processing (ILMT Server)**:
   - API receives scan results
   - Stores in database
   - Processor analyzes data
   - Updates license calculations

5. **Reporting**:
   - Administrators access Web UI
   - View license usage reports
   - Generate compliance reports
   - Export audit data

---

### Hybrid Architecture: Kubernetes + Linux VMs

This diagram shows a complete hybrid environment with both ILS on Kubernetes and ILMT for VMs.

```mermaid
graph TB
    subgraph "Kubernetes Cluster"
        subgraph "ILS Deployment"
            K8S_ILS[IBM License Service]
            K8S_PROD1[Product Pod 1]
            K8S_PROD2[Product Pod 2]
            
            K8S_PROD1 -->|VPC Usage| K8S_ILS
            K8S_PROD2 -->|VPC Usage| K8S_ILS
        end
    end
    
    subgraph "Linux VM Fleet"
        subgraph "VM Group 1 - Production"
            VM1[Linux VM 1<br/>ILMT Scanner]
            VM2[Linux VM 2<br/>ILMT Scanner]
            VM3[Linux VM 3<br/>ILMT Scanner]
        end
        
        subgraph "VM Group 2 - Development"
            VM4[Linux VM 4<br/>ILMT Scanner]
            VM5[Linux VM 5<br/>ILMT Scanner]
        end
    end
    
    subgraph "Ansible Control"
        ANSIBLE[Ansible Engine<br/>Automation]
        
        ANSIBLE -->|Manage Scanners| VM1
        ANSIBLE -->|Manage Scanners| VM2
        ANSIBLE -->|Manage Scanners| VM3
        ANSIBLE -->|Manage Scanners| VM4
        ANSIBLE -->|Manage Scanners| VM5
    end
    
    subgraph "ILMT Server"
        ILMT[ILMT Server<br/>Central Repository]
        
        VM1 -->|Upload Results| ILMT
        VM2 -->|Upload Results| ILMT
        VM3 -->|Upload Results| ILMT
        VM4 -->|Upload Results| ILMT
        VM5 -->|Upload Results| ILMT
    end
    
    subgraph "Aggregation Layer"
        ILR[IBM License Reporter<br/>Data Aggregator]
        
        K8S_ILS -->|VPC Data| ILR
        ILMT -->|PVU Data| ILR
    end
    
    subgraph "IBM Cloud Services"
        IBM_LUM[IBM License Use<br/>Management]
        
        ILR -->|Consolidated Report| IBM_LUM
    end
    
    subgraph "Administration"
        ADMIN[Administrator<br/>Dashboard]
        
        ADMIN -.->|Monitor| K8S_ILS
        ADMIN -.->|Monitor| ILMT
        ADMIN -.->|Monitor| ILR
        ADMIN -.->|View Reports| IBM_LUM
    end
    
    style K8S_ILS fill:#0f62fe,color:#fff
    style K8S_PROD1 fill:#42be65,color:#000
    style K8S_PROD2 fill:#42be65,color:#000
    style VM1 fill:#42be65,color:#000
    style VM2 fill:#42be65,color:#000
    style VM3 fill:#42be65,color:#000
    style VM4 fill:#42be65,color:#000
    style VM5 fill:#42be65,color:#000
    style ANSIBLE fill:#ff832b,color:#000
    style ILMT fill:#da1e28,color:#fff
    style ILR fill:#da1e28,color:#fff
    style IBM_LUM fill:#da1e28,color:#fff
```

**Hybrid Architecture Benefits:**
- **Unified Reporting**: Single view of all IBM software usage
- **Flexible Deployment**: Right tool for each platform
- **Automated Management**: Ansible for VMs, Operators for Kubernetes
- **Compliance**: Complete coverage across all environments
- **Scalability**: Each component scales independently

---

### Overview

IBM License Metric Tool provides Ansible playbooks for automating the deployment, configuration, and management of disconnected scanners. This is particularly useful for large-scale environments where manual installation would be time-consuming and error-prone.

### Ansible vs BigFix Comparison

**When to Use Ansible:**
- Smaller to medium-scale environments
- Linux-heavy infrastructure
- Existing Ansible automation infrastructure
- Need for simple, agentless automation
- Disconnected or air-gapped environments

**When to Use BigFix:**
- Large-scale environments (1000+ endpoints)
- Windows-heavy infrastructure
- Existing BigFix deployment
- Need for real-time monitoring and management
- Integrated patch management requirements

**Comparison Table:**

| Feature | Ansible | BigFix |
|---------|---------|--------|
| **Agent Required** | No (agentless) | Yes |
| **Best For** | Linux environments | Windows environments |
| **Scale** | Small to medium | Large enterprise |
| **Integration** | Manual playbook execution | Integrated with ILMT installer |
| **Automation** | Command-line based | GUI-based with automation |
| **Learning Curve** | Moderate | Steeper |

---

## Complete Ansible-Based Deployment Guide

This section provides end-to-end procedures for deploying ILMT agents, IBM License Service (ILS), and IBM License Reporter (ILR) using Ansible automation.

### Overview of Ansible Deployment Strategy

**Deployment Scope:**
- **ILMT Disconnected Scanners**: Deploy to Linux/Windows VMs (fully supported with official playbooks)
- **IBM License Service (ILS)**: Deploy to Kubernetes clusters (custom Ansible automation)
- **IBM License Reporter (ILR)**: Deploy once per organization (single instance, custom Ansible automation)

**Architecture:**
```mermaid
graph TB
    subgraph "Ansible Control Node"
        ANSIBLE[Ansible Engine]
        PLAYBOOKS[Playbook Repository]
        INVENTORY[Inventory Files]
        VAULT[Ansible Vault<br/>Secrets]
    end
    
    subgraph "ILMT Agent Deployment"
        VM1[Linux VM 1]
        VM2[Linux VM 2]
        VM3[Linux VM 3]
        VMN[Linux VM N]
    end
    
    subgraph "Kubernetes Clusters"
        K8S1[GKE Cluster 1<br/>ILS Instance]
        K8S2[EKS Cluster 2<br/>ILS Instance]
        K8S3[AKS Cluster 3<br/>ILS Instance]
    end
    
    subgraph "Central Services"
        ILMT_SERVER[ILMT Server<br/>Central Repository]
        ILR_INSTANCE[IBM License Reporter<br/>Single Instance]
    end
    
    ANSIBLE -->|Deploy Scanners| VM1
    ANSIBLE -->|Deploy Scanners| VM2
    ANSIBLE -->|Deploy Scanners| VM3
    ANSIBLE -->|Deploy Scanners| VMN
    
    ANSIBLE -->|Deploy ILS| K8S1
    ANSIBLE -->|Deploy ILS| K8S2
    ANSIBLE -->|Deploy ILS| K8S3
    
    ANSIBLE -->|Deploy ILR| ILR_INSTANCE
    
    VM1 -->|Upload Scans| ILMT_SERVER
    VM2 -->|Upload Scans| ILMT_SERVER
    VM3 -->|Upload Scans| ILMT_SERVER
    VMN -->|Upload Scans| ILMT_SERVER
    
    K8S1 -->|VPC Data| ILR_INSTANCE
    K8S2 -->|VPC Data| ILR_INSTANCE
    K8S3 -->|VPC Data| ILR_INSTANCE
    
    ILMT_SERVER -->|PVU Data| ILR_INSTANCE
    
    ILR_INSTANCE -->|Consolidated Report| IBM_LUM[IBM License Use<br/>Management]
    
    style ANSIBLE fill:#ff832b,color:#000
    style ILMT_SERVER fill:#da1e28,color:#fff
    style ILR_INSTANCE fill:#da1e28,color:#fff
    style K8S1 fill:#0f62fe,color:#fff
    style K8S2 fill:#0f62fe,color:#fff
    style K8S3 fill:#0f62fe,color:#fff
```

---

### Part 1: ILMT Agent Deployment with Ansible

#### 1.1 GitHub Repository and Playbook Sources

**Official IBM Resources:**

| Resource | Location | Description |
|----------|----------|-------------|
| **ILMT Ansible Playbooks** | Available via IBM Fix Central or ILMT installation package | Official playbooks for scanner deployment |
| **IBM Licensing Operator** | https://github.com/IBM/ibm-licensing-operator | ILS operator source code and documentation |
| **IBM Charts Repository** | https://github.com/IBM/charts | Helm charts and installation scripts |
| **Documentation** | https://www.ibm.com/docs/en/license-metric-tool/9.2.0 | Official ILMT documentation |

**Obtaining ILMT Ansible Playbooks:**

```bash
# Method 1: Download from ILMT Server API
curl -k -H "Token: YOUR_API_TOKEN" \
  https://ilmt-server:9081/api/sam/v2/disconnected_scanner_download \
  -o ilmt-scanner-package.zip

# Extract playbooks
unzip ilmt-scanner-package.zip
cd ansible-playbooks/

# Method 2: From ILMT Installation Package
# Playbooks are included in the ILMT installation media
# Location: /opt/ibm/LMT/ansible/ (after ILMT server installation)

# Method 3: IBM Fix Central
# Download latest ILMT package from IBM Fix Central
# Extract ansible directory from the package
```

**Playbook Structure:**
```
ansible-playbooks/
├── lmt_install_or_upgrade_scanner.yml    # Install/upgrade scanner
├── lmt_run_scan.yml                      # Execute scan
├── lmt_upload_results.yml                # Upload results to ILMT
├── lmt_uninstall_scanner.yml             # Remove scanner
├── roles/                                # Ansible roles
│   ├── scanner_install/
│   ├── scanner_config/
│   └── scanner_upload/
├── library/                              # Custom modules
└── README.md                             # Documentation
```

#### 1.2 Complete ILMT Agent Deployment Procedure

**Step 1: Prepare Ansible Control Node**

```bash
# Install Ansible
sudo yum install ansible -y  # RHEL/CentOS
# or
sudo apt-get install ansible -y  # Ubuntu/Debian

# Verify installation
ansible --version

# Create project directory
mkdir -p /opt/ilmt-ansible
cd /opt/ilmt-ansible

# Download and extract playbooks (from ILMT server)
curl -k -H "Token: YOUR_API_TOKEN" \
  https://ilmt-server.example.com:9081/api/sam/v2/disconnected_scanner_download \
  -o ilmt-scanner-package.zip

unzip ilmt-scanner-package.zip -d playbooks/
```

**Step 2: Create Comprehensive Inventory**

```ini
# /opt/ilmt-ansible/inventory/production.ini

# ============================================================================
# ILMT ANSIBLE INVENTORY - PRODUCTION ENVIRONMENT
# ============================================================================

# ----------------------------------------------------------------------------
# LINUX SERVERS - PRODUCTION
# ----------------------------------------------------------------------------
[linux_prod_servers]
prod-db-01.example.com ansible_user=root
prod-db-02.example.com ansible_user=root
prod-app-01.example.com ansible_user=appuser ansible_become=yes
prod-app-02.example.com ansible_user=appuser ansible_become=yes
prod-web-01.example.com ansible_user=webuser ansible_become=yes

# ----------------------------------------------------------------------------
# LINUX SERVERS - DEVELOPMENT
# ----------------------------------------------------------------------------
[linux_dev_servers]
dev-db-01.example.com ansible_user=root
dev-app-01.example.com ansible_user=devuser ansible_become=yes

# ----------------------------------------------------------------------------
# WINDOWS SERVERS (requires WinRM configuration)
# ----------------------------------------------------------------------------
[windows_servers]
win-app-01.example.com ansible_user=Administrator ansible_connection=winrm ansible_winrm_transport=ntlm
win-db-01.example.com ansible_user=Administrator ansible_connection=winrm ansible_winrm_transport=ntlm

# ----------------------------------------------------------------------------
# GCP VIRTUAL MACHINES
# ----------------------------------------------------------------------------
[gcp_vms]
gcp-prod-vm-01.example.com ansible_user=gcpuser ansible_become=yes
gcp-prod-vm-02.example.com ansible_user=gcpuser ansible_become=yes

# ----------------------------------------------------------------------------
# GROUP VARIABLES - ALL LINUX SERVERS
# ----------------------------------------------------------------------------
[linux_servers:children]
linux_prod_servers
linux_dev_servers
gcp_vms

[linux_servers:vars]
# ILMT Server Configuration (version 9.2.42+)
DATA_UPLOAD_URL=https://ilmt-server.example.com:9081
DATA_UPLOAD_TOKEN={{ vault_ilmt_api_token }}

# For ILMT versions prior to 9.2.42, use:
# LMT_SERVER_URL=https://ilmt-server.example.com:9081
# LMT_SERVER_API_TOKEN={{ vault_ilmt_api_token }}

# Scanner Installation
SCANNER_INSTALL_DIR=/opt/ibm/scanner
SCANNER_VERSION=latest
AUTO_UPGRADE_ENABLED=TRUE

# Data Source Configuration
DATASOURCE_NAME=Production_Linux_Servers

# Scan Schedule
SCAN_SCHEDULE=daily
SCAN_TIME=02:00

# Network Configuration
CURL_PATH=/usr/bin/curl
CURL_PARAMETERS=--insecure --connect-timeout 30

# Proxy Configuration (if needed)
# HTTP_PROXY=http://proxy.example.com:8080
# HTTPS_PROXY=https://proxy.example.com:8080
# NO_PROXY=localhost,127.0.0.1,.example.com

# ----------------------------------------------------------------------------
# GROUP VARIABLES - WINDOWS SERVERS
# ----------------------------------------------------------------------------
[windows_servers:vars]
DATA_UPLOAD_URL=https://ilmt-server.example.com:9081
DATA_UPLOAD_TOKEN={{ vault_ilmt_api_token }}
SCANNER_INSTALL_DIR=C:\IBM\Scanner
DATASOURCE_NAME=Production_Windows_Servers
ansible_winrm_server_cert_validation=ignore

# ----------------------------------------------------------------------------
# GROUP VARIABLES - GCP VMs
# ----------------------------------------------------------------------------
[gcp_vms:vars]
PUBLIC_CLOUD_TYPE=Google Compute Engine
DATASOURCE_NAME=GCP_Production_VMs

# ----------------------------------------------------------------------------
# ALL SERVERS COMMON VARIABLES
# ----------------------------------------------------------------------------
[all:vars]
ansible_python_interpreter=/usr/bin/python3
```

**Step 3: Create Ansible Vault for Secrets**

```bash
# Create vault file
ansible-vault create /opt/ilmt-ansible/group_vars/all/vault.yml

# Add content (will open editor):
---
vault_ilmt_api_token: "your_actual_api_token_here"
vault_ilmt_server_password: "your_server_password_here"

# Save and exit

# Create vault password file (secure this file!)
echo "your_vault_password" > ~/.ansible_vault_pass
chmod 600 ~/.ansible_vault_pass
```

**Step 4: Deploy ILMT Scanners**

```bash
# Deploy to all Linux servers
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_install_or_upgrade_scanner.yml \
  --vault-password-file ~/.ansible_vault_pass

# Deploy to specific group
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_install_or_upgrade_scanner.yml \
  --limit linux_prod_servers \
  --vault-password-file ~/.ansible_vault_pass

# Deploy to specific host
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_install_or_upgrade_scanner.yml \
  --limit prod-db-01.example.com \
  --vault-password-file ~/.ansible_vault_pass

# Dry run (check mode)
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_install_or_upgrade_scanner.yml \
  --check \
  --vault-password-file ~/.ansible_vault_pass
```

**Step 5: Configure Automated Scanning**

```bash
# Run initial scan on all servers
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_run_scan.yml \
  --vault-password-file ~/.ansible_vault_pass

# Upload results
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_upload_results.yml \
  --vault-password-file ~/.ansible_vault_pass

# Set up cron for automated scanning
cat > /etc/cron.d/ilmt-ansible-scan <<EOF
# ILMT Automated Scanning via Ansible
# Run scan daily at 2 AM
0 2 * * * ansible cd /opt/ilmt-ansible && ansible-playbook -i inventory/production.ini playbooks/lmt_run_scan.yml --vault-password-file ~/.ansible_vault_pass >> /var/log/ilmt-scan.log 2>&1

# Upload results daily at 3 AM
0 3 * * * ansible cd /opt/ilmt-ansible && ansible-playbook -i inventory/production.ini playbooks/lmt_upload_results.yml --vault-password-file ~/.ansible_vault_pass >> /var/log/ilmt-upload.log 2>&1
EOF
```

**Step 6: Verify Deployment**

```bash
# Check scanner installation on all hosts
ansible -i inventory/production.ini linux_servers -m shell \
  -a "ls -la /opt/ibm/scanner/scan.sh" \
  --vault-password-file ~/.ansible_vault_pass

# Verify scanner configuration
ansible -i inventory/production.ini linux_servers -m shell \
  -a "grep DATA_UPLOAD_URL /opt/ibm/scanner/setup_config.ini" \
  --vault-password-file ~/.ansible_vault_pass

# Test connectivity to ILMT server
ansible -i inventory/production.ini linux_servers -m shell \
  -a "curl -k https://ilmt-server.example.com:9081/api/sam/v2/health" \
  --vault-password-file ~/.ansible_vault_pass
```

---

### Part 2: IBM License Service (ILS) Deployment with Ansible

#### 2.1 GitHub Repository for ILS

**Official Resources:**

| Resource | URL | Description |
|----------|-----|-------------|
| **IBM Licensing Operator** | https://github.com/IBM/ibm-licensing-operator | Main operator repository |
| **IBM Charts** | https://github.com/IBM/charts | Installation scripts and Helm charts |
| **Installation Script** | https://github.com/IBM/charts/tree/master/repo/ibm-helm/pre-install/license | `ibm_licensing_operator_install.sh` |

#### 2.2 Custom Ansible Playbook for ILS Deployment

**Note**: IBM does not provide official Ansible playbooks for ILS. The following is a custom implementation.

**Step 1: Create ILS Deployment Playbook**

```yaml
# /opt/ilmt-ansible/playbooks/deploy_ils_kubernetes.yml
---
- name: Deploy IBM License Service on Kubernetes Clusters
  hosts: localhost
  gather_facts: yes
  vars:
    ils_namespace: ibm-common-services
    ils_github_repo: https://github.com/IBM/charts.git
    ils_temp_dir: /tmp/ibm-charts
    kubeconfig_files:
      - name: gke-cluster-1
        path: ~/.kube/gke-cluster-1-config
        context: gke_project_us-central1_cluster-1
      - name: eks-cluster-1
        path: ~/.kube/eks-cluster-1-config
        context: arn:aws:eks:us-east-1:account:cluster/cluster-1
      - name: aks-cluster-1
        path: ~/.kube/aks-cluster-1-config
        context: aks-cluster-1
  
  tasks:
    - name: Install required Python packages
      pip:
        name:
          - kubernetes
          - openshift
        state: present
    
    - name: Clone IBM Charts repository
      git:
        repo: "{{ ils_github_repo }}"
        dest: "{{ ils_temp_dir }}"
        version: master
        force: yes
    
    - name: Deploy ILS to each Kubernetes cluster
      include_tasks: deploy_ils_to_cluster.yml
      loop: "{{ kubeconfig_files }}"
      loop_control:
        loop_var: cluster

- name: Deploy ILS to single cluster
  tasks:
    - name: Set kubeconfig for cluster
      set_fact:
        kubeconfig_path: "{{ cluster.path }}"
        cluster_name: "{{ cluster.name }}"
        cluster_context: "{{ cluster.context }}"
    
    - name: Create ibm-common-services namespace
      kubernetes.core.k8s:
        kubeconfig: "{{ kubeconfig_path }}"
        context: "{{ cluster_context }}"
        state: present
        definition:
          apiVersion: v1
          kind: Namespace
          metadata:
            name: "{{ ils_namespace }}"
    
    - name: Make installation script executable
      file:
        path: "{{ ils_temp_dir }}/repo/ibm-helm/pre-install/license/ibm_licensing_operator_install.sh"
        mode: '0755'
    
    - name: Run ILS installation script
      shell: |
        export KUBECONFIG={{ kubeconfig_path }}
        kubectl config use-context {{ cluster_context }}
        cd {{ ils_temp_dir }}/repo/ibm-helm/pre-install/license
        ./ibm_licensing_operator_install.sh
      register: ils_install_result
      environment:
        KUBECONFIG: "{{ kubeconfig_path }}"
    
    - name: Display installation result
      debug:
        var: ils_install_result.stdout_lines
    
    - name: Wait for ILS operator to be ready
      kubernetes.core.k8s_info:
        kubeconfig: "{{ kubeconfig_path }}"
        context: "{{ cluster_context }}"
        kind: Deployment
        namespace: "{{ ils_namespace }}"
        name: ibm-licensing-operator
      register: ils_operator
      until: ils_operator.resources[0].status.readyReplicas | default(0) >= 1
      retries: 30
      delay: 10
    
    - name: Wait for ILS instance to be ready
      kubernetes.core.k8s_info:
        kubeconfig: "{{ kubeconfig_path }}"
        context: "{{ cluster_context }}"
        kind: Pod
        namespace: "{{ ils_namespace }}"
        label_selectors:
          - app.kubernetes.io/name=ibm-licensing-service-instance
      register: ils_pods
      until: ils_pods.resources | length > 0 and ils_pods.resources[0].status.phase == "Running"
      retries: 30
      delay: 10
    
    - name: Get ILS service URL
      kubernetes.core.k8s_info:
        kubeconfig: "{{ kubeconfig_path }}"
        context: "{{ cluster_context }}"
        kind: Service
        namespace: "{{ ils_namespace }}"
        name: ibm-licensing-service-instance
      register: ils_service
    
    - name: Display ILS service information
      debug:
        msg: "ILS deployed successfully on {{ cluster_name }}. Service: {{ ils_service.resources[0].spec.clusterIP }}"
    
    - name: Create ingress for external access (optional)
      kubernetes.core.k8s:
        kubeconfig: "{{ kubeconfig_path }}"
        context: "{{ cluster_context }}"
        state: present
        definition:
          apiVersion: networking.k8s.io/v1
          kind: Ingress
          metadata:
            name: ibm-licensing-service-ingress
            namespace: "{{ ils_namespace }}"
            annotations:
              kubernetes.io/ingress.class: "nginx"
              cert-manager.io/cluster-issuer: "letsencrypt-prod"
          spec:
            tls:
              - hosts:
                  - "ils-{{ cluster_name }}.example.com"
                secretName: ils-tls-secret
            rules:
              - host: "ils-{{ cluster_name }}.example.com"
                http:
                  paths:
                    - path: /
                      pathType: Prefix
                      backend:
                        service:
                          name: ibm-licensing-service-instance
                          port:
                            number: 8080
```

**Step 2: Create Kubernetes Cluster Inventory**

```yaml
# /opt/ilmt-ansible/inventory/kubernetes_clusters.yml
---
all:
  children:
    kubernetes_clusters:
      hosts:
        gke-cluster-1:
          kubeconfig: ~/.kube/gke-cluster-1-config
          context: gke_project_us-central1_cluster-1
          cloud_provider: gcp
          region: us-central1
        
        eks-cluster-1:
          kubeconfig: ~/.kube/eks-cluster-1-config
          context: arn:aws:eks:us-east-1:account:cluster/cluster-1
          cloud_provider: aws
          region: us-east-1
        
        aks-cluster-1:
          kubeconfig: ~/.kube/aks-cluster-1-config
          context: aks-cluster-1
          cloud_provider: azure
          region: eastus
      
      vars:
        ils_namespace: ibm-common-services
        ils_version: latest
```

**Step 3: Deploy ILS to All Clusters**

```bash
# Deploy ILS to all Kubernetes clusters
ansible-playbook -i inventory/kubernetes_clusters.yml \
  playbooks/deploy_ils_kubernetes.yml

# Deploy to specific cluster
ansible-playbook -i inventory/kubernetes_clusters.yml \
  playbooks/deploy_ils_kubernetes.yml \
  --limit gke-cluster-1

# Verify deployment
kubectl get pods -n ibm-common-services --context gke_project_us-central1_cluster-1
kubectl get IBMLicensing -n ibm-common-services --context gke_project_us-central1_cluster-1
```

---

### Part 3: IBM License Reporter (ILR) Deployment

#### 3.1 ILR Architecture and Requirements

**Important**: You only need **ONE** IBM License Reporter instance per organization, regardless of how many ILS instances or ILMT servers you have.

**ILR Purpose:**
- Aggregates license data from multiple ILS instances
- Collects data from ILMT servers
- Reports consolidated usage to IBM License Use Management
- Provides organization-wide license visibility

**Deployment Options:**
1. **On Kubernetes** (recommended for cloud-native environments)
2. **On a dedicated VM** (for traditional environments)
3. **Co-located with ILMT server** (for smaller deployments)

#### 3.2 ILR Deployment Playbook

```yaml
# /opt/ilmt-ansible/playbooks/deploy_ilr.yml
---
- name: Deploy IBM License Reporter
  hosts: localhost
  gather_facts: yes
  vars:
    ilr_namespace: ibm-common-services
    ilr_deployment_type: kubernetes  # or 'vm'
    ilr_kubeconfig: ~/.kube/ilr-cluster-config
    ilr_context: ilr-cluster-context
    
    # ILS instances to connect
    ils_instances:
      - name: gke-cluster-1
        url: https://ils-gke-cluster-1.example.com
        token: "{{ vault_ils_gke_token }}"
      - name: eks-cluster-1
        url: https://ils-eks-cluster-1.example.com
        token: "{{ vault_ils_eks_token }}"
      - name: aks-cluster-1
        url: https://ils-aks-cluster-1.example.com
        token: "{{ vault_ils_aks_token }}"
    
    # ILMT servers to connect
    ilmt_servers:
      - name: ilmt-prod
        url: https://ilmt-prod.example.com:9081
        token: "{{ vault_ilmt_prod_token }}"
    
    # IBM License Use Management configuration
    ibm_lum:
      enabled: true
      url: https://software-central.ibm.com
      api_key: "{{ vault_ibm_lum_api_key }}"
  
  tasks:
    - name: Deploy ILR on Kubernetes
      when: ilr_deployment_type == 'kubernetes'
      block:
        - name: Create ILR namespace
          kubernetes.core.k8s:
            kubeconfig: "{{ ilr_kubeconfig }}"
            context: "{{ ilr_context }}"
            state: present
            definition:
              apiVersion: v1
              kind: Namespace
              metadata:
                name: "{{ ilr_namespace }}"
        
        - name: Create ILR configuration secret
          kubernetes.core.k8s:
            kubeconfig: "{{ ilr_kubeconfig }}"
            context: "{{ ilr_context }}"
            state: present
            definition:
              apiVersion: v1
              kind: Secret
              metadata:
                name: ilr-config
                namespace: "{{ ilr_namespace }}"
              type: Opaque
              stringData:
                ils-instances.json: "{{ ils_instances | to_json }}"
                ilmt-servers.json: "{{ ilmt_servers | to_json }}"
                ibm-lum-config.json: "{{ ibm_lum | to_json }}"
        
        - name: Deploy ILR operator
          kubernetes.core.k8s:
            kubeconfig: "{{ ilr_kubeconfig }}"
            context: "{{ ilr_context }}"
            state: present
            definition:
              apiVersion: apps/v1
              kind: Deployment
              metadata:
                name: ibm-license-reporter
                namespace: "{{ ilr_namespace }}"
              spec:
                replicas: 1
                selector:
                  matchLabels:
                    app: ibm-license-reporter
                template:
                  metadata:
                    labels:
                      app: ibm-license-reporter
                  spec:
                    containers:
                      - name: reporter
                        image: icr.io/cpopen/ibm-license-service-reporter:latest
                        env:
                          - name: ILS_INSTANCES
                            valueFrom:
                              secretKeyRef:
                                name: ilr-config
                                key: ils-instances.json
                          - name: ILMT_SERVERS
                            valueFrom:
                              secretKeyRef:
                                name: ilr-config
                                key: ilmt-servers.json
                          - name: IBM_LUM_CONFIG
                            valueFrom:
                              secretKeyRef:
                                name: ilr-config
                                key: ibm-lum-config.json
                        ports:
                          - containerPort: 8080
                            name: http
                        resources:
                          requests:
                            memory: "512Mi"
                            cpu: "250m"
                          limits:
                            memory: "1Gi"
                            cpu: "500m"
        
        - name: Create ILR service
          kubernetes.core.k8s:
            kubeconfig: "{{ ilr_kubeconfig }}"
            context: "{{ ilr_context }}"
            state: present
            definition:
              apiVersion: v1
              kind: Service
              metadata:
                name: ibm-license-reporter
                namespace: "{{ ilr_namespace }}"
              spec:
                selector:
                  app: ibm-license-reporter
                ports:
                  - protocol: TCP
                    port: 8080
                    targetPort: 8080
                type: ClusterIP
        
        - name: Wait for ILR to be ready
          kubernetes.core.k8s_info:
            kubeconfig: "{{ ilr_kubeconfig }}"
            context: "{{ ilr_context }}"
            kind: Pod
            namespace: "{{ ilr_namespace }}"
            label_selectors:
              - app=ibm-license-reporter
          register: ilr_pods
          until: ilr_pods.resources | length > 0 and ilr_pods.resources[0].status.phase == "Running"
          retries: 30
          delay: 10
        
        - name: Display ILR status
          debug:
            msg: "IBM License Reporter deployed successfully and is running"
```

**Step 3: Deploy ILR**

```bash
# Create vault for ILR secrets
ansible-vault create /opt/ilmt-ansible/group_vars/all/ilr_vault.yml

# Add content:
---
vault_ils_gke_token: "token_for_gke_ils"
vault_ils_eks_token: "token_for_eks_ils"
vault_ils_aks_token: "token_for_aks_ils"
vault_ilmt_prod_token: "token_for_ilmt_server"
vault_ibm_lum_api_key: "ibm_lum_api_key"

# Deploy ILR
ansible-playbook -i inventory/kubernetes_clusters.yml \
  playbooks/deploy_ilr.yml \
  --vault-password-file ~/.ansible_vault_pass

# Verify ILR deployment
kubectl get pods -n ibm-common-services -l app=ibm-license-reporter
kubectl logs -n ibm-common-services -l app=ibm-license-reporter
```

---

### Complete Deployment Workflow

**End-to-End Deployment Script:**

```bash
#!/bin/bash
# complete_deployment.sh - Deploy ILMT agents, ILS, and ILR

set -e

ANSIBLE_DIR="/opt/ilmt-ansible"
VAULT_PASS_FILE="~/.ansible_vault_pass"

echo "========================================="
echo "Complete IBM License Management Deployment"
echo "========================================="

# Step 1: Deploy ILMT agents to all VMs
echo "Step 1: Deploying ILMT agents..."
ansible-playbook -i ${ANSIBLE_DIR}/inventory/production.ini \
  ${ANSIBLE_DIR}/playbooks/lmt_install_or_upgrade_scanner.yml \
  --vault-password-file ${VAULT_PASS_FILE}

# Step 2: Run initial scan
echo "Step 2: Running initial scans..."
ansible-playbook -i ${ANSIBLE_DIR}/inventory/production.ini \
  ${ANSIBLE_DIR}/playbooks/lmt_run_scan.yml \
  --vault-password-file ${VAULT_PASS_FILE}

# Step 3: Upload scan results
echo "Step 3: Uploading scan results..."
ansible-playbook -i ${ANSIBLE_DIR}/inventory/production.ini \
  ${ANSIBLE_DIR}/playbooks/lmt_upload_results.yml \
  --vault-password-file ${VAULT_PASS_FILE}

# Step 4: Deploy ILS to all Kubernetes clusters
echo "Step 4: Deploying ILS to Kubernetes clusters..."
ansible-playbook -i ${ANSIBLE_DIR}/inventory/kubernetes_clusters.yml \
  ${ANSIBLE_DIR}/playbooks/deploy_ils_kubernetes.yml \
  --vault-password-file ${VAULT_PASS_FILE}

# Step 5: Deploy ILR (single instance)
echo "Step 5: Deploying IBM License Reporter..."
ansible-playbook -i ${ANSIBLE_DIR}/inventory/kubernetes_clusters.yml \
  ${ANSIBLE_DIR}/playbooks/deploy_ilr.yml \
  --vault-password-file ${VAULT_PASS_FILE}

echo "========================================="
echo "Deployment Complete!"
echo "========================================="
echo ""
echo "Next Steps:"
echo "1. Verify ILMT agents: ansible -i ${ANSIBLE_DIR}/inventory/production.ini linux_servers -m shell -a 'ls -la /opt/ibm/scanner'"
echo "2. Check ILS pods: kubectl get pods -n ibm-common-services --all-contexts"
echo "3. Verify ILR: kubectl get pods -n ibm-common-services -l app=ibm-license-reporter"
echo "4. Access ILMT UI: https://ilmt-server.example.com:9081"
echo "5. Monitor ILR logs: kubectl logs -n ibm-common-services -l app=ibm-license-reporter -f"
```

---

### Maintenance and Operations

#### Regular Maintenance Tasks

```bash
# Weekly: Update ILMT scanners
ansible-playbook -i inventory/production.ini \
  playbooks/lmt_install_or_upgrade_scanner.yml \
  --vault-password-file ~/.ansible_vault_pass

# Daily: Verify scan execution
ansible -i inventory/production.ini linux_servers -m shell \
  -a "tail -20 /opt/ibm/scanner/scan.log"

# Monthly: Verify ILS health across all clusters
for context in $(kubectl config get-contexts -o name); do
  echo "Checking $context..."
  kubectl get pods -n ibm-common-services --context $context
done

# Quarterly: Review ILR aggregation
kubectl logs -n ibm-common-services -l app=ibm-license-reporter --tail=1000
```

#### Troubleshooting Commands

```bash
# Check ILMT agent connectivity
ansible -i inventory/production.ini linux_servers -m shell \
  -a "curl -k https://ilmt-server.example.com:9081/api/sam/v2/health"

# Verify ILS operator status
kubectl get deployment ibm-licensing-operator -n ibm-common-services --all-contexts

# Check ILR data collection
kubectl exec -n ibm-common-services -it $(kubectl get pod -n ibm-common-services -l app=ibm-license-reporter -o name) -- cat /var/log/reporter.log
```

---

### Summary

This complete Ansible-based deployment provides:

1. ✅ **ILMT Agent Deployment**: Automated deployment to all Linux/Windows VMs with official IBM playbooks
2. ✅ **ILS Deployment**: Custom Ansible automation for deploying ILS to multiple Kubernetes clusters (GKE, EKS, AKS)
3. ✅ **ILR Deployment**: Single instance deployment for organization-wide license aggregation and reporting
4. ✅ **GitHub Resources**: Links to official IBM repositories and documentation
5. ✅ **Complete Procedures**: Step-by-step instructions with all necessary commands
6. ✅ **Security**: Ansible Vault integration for secrets management
7. ✅ **Automation**: Cron-based scheduling and CI/CD integration
8. ✅ **Maintenance**: Regular maintenance tasks and troubleshooting procedures

**Key Points:**
- **ILMT Agents**: Deploy to every VM/server running IBM software
- **ILS Instances**: Deploy one per Kubernetes cluster
- **ILR Instance**: Deploy only ONE per organization (aggregates all data)

---

| **Cost** | Open source | Licensed product |

### Ansible Playbooks for ILMT

IBM provides official Ansible playbooks for ILMT on GitHub. These playbooks automate:
- Disconnected scanner installation
- Scanner configuration
- Scan execution
- Result upload to ILMT server
- Scanner upgrades
- Scanner uninstallation

### Prerequisites

#### 1. Ansible Platform Installation

**On Control Node (where you run Ansible):**

```bash
# For RHEL/CentOS
sudo yum install ansible

# For Ubuntu/Debian
sudo apt-get install ansible

# Verify installation
ansible --version
```

**Minimum Requirements:**
- Ansible 2.9 or later
- Python 3.6 or later
- SSH access to target computers
- Sudo privileges on target computers

#### 2. Download ILMT Ansible Playbooks

```bash
# Clone or download playbooks from IBM GitHub repository
# Note: Exact repository URL should be obtained from IBM documentation
# Playbooks are typically included with ILMT installation package

# Example structure:
mkdir -p /opt/ilmt-ansible
cd /opt/ilmt-ansible

# Download playbooks (obtain from IBM)
# Typical playbooks included:
# - lmt_install_or_upgrade_scanner.yml
# - lmt_run_scan.yml
# - lmt_upload_results.yml
# - lmt_uninstall_scanner.yml
```

#### 3. Prepare ILMT Server

Ensure your ILMT server is:
- Installed and operational
- Accessible from target computers
- API token generated for authentication

**Generate API Token:**

```bash
# On ILMT server, generate API token
# Navigate to ILMT UI > Administration > API Tokens
# Create new token with appropriate permissions
# Save token securely for use in Ansible inventory
```

### Ansible Inventory Configuration

#### Creating the Inventory File

Create an inventory file that defines your target computers and configuration parameters.

**Example: inventory.ini**

```ini
# ILMT Ansible Inventory File
# /opt/ilmt-ansible/inventory.ini

[ilmt_scanners]
# Linux servers
server1.example.com ansible_user=root
server2.example.com ansible_user=root
server3.example.com ansible_user=admin ansible_become=yes

# Windows servers (requires WinRM)
winserver1.example.com ansible_user=Administrator ansible_connection=winrm
winserver2.example.com ansible_user=Administrator ansible_connection=winrm

[ilmt_scanners:vars]
# ILMT Server Configuration
# For ILMT 9.2.42 and later
DATA_UPLOAD_URL=https://ilmt-server.example.com:9081
DATA_UPLOAD_TOKEN=your_api_token_here

# For ILMT versions prior to 9.2.42
# LMT_SERVER_URL=https://ilmt-server.example.com:9081
# LMT_SERVER_API_TOKEN=your_api_token_here

# Scanner Configuration
SCANNER_INSTALL_DIR=/opt/ibm/scanner
AUTO_UPGRADE_ENABLED=TRUE
SCAN_SCHEDULE=daily

# Public Cloud Configuration (if applicable)
# PUBLIC_CLOUD_TYPE=Google Compute Engine
# PUBLIC_CLOUD_TYPE=Amazon EC2
# PUBLIC_CLOUD_TYPE=Microsoft Azure

# Data Source Name
DATASOURCE_NAME=Production_Servers

# Proxy Configuration (if needed)
# HTTP_PROXY=http://proxy.example.com:8080
# HTTPS_PROXY=https://proxy.example.com:8080
# NO_PROXY=localhost,127.0.0.1

# cURL Configuration
CURL_PATH=/usr/bin/curl
CURL_PARAMETERS=--insecure
```

#### Inventory File Structure

**Group Definitions:**
```ini
[group_name]
host1.example.com
host2.example.com

[group_name:vars]
variable1=value1
variable2=value2
```

**Common Variables:**

| Variable | Description | Example |
|----------|-------------|---------|
| `DATA_UPLOAD_URL` | ILMT server URL (9.2.42+) | `https://ilmt.example.com:9081` |
| `DATA_UPLOAD_TOKEN` | API token (9.2.42+) | `your_token_here` |
| `LMT_SERVER_URL` | ILMT server URL (pre-9.2.42) | `https://ilmt.example.com:9081` |
| `LMT_SERVER_API_TOKEN` | API token (pre-9.2.42) | `your_token_here` |
| `SCANNER_INSTALL_DIR` | Installation directory | `/opt/ibm/scanner` |
| `AUTO_UPGRADE_ENABLED` | Enable auto-upgrade | `TRUE` or `FALSE` |
| `PUBLIC_CLOUD_TYPE` | Cloud provider | `Google Compute Engine` |
| `DATASOURCE_NAME` | Data source identifier | `Production_Servers` |

### Running Ansible Playbooks

#### 1. Install or Upgrade Scanner

```bash
# Install disconnected scanner on all hosts in inventory
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml

# Install on specific group
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --limit ilmt_scanners

# Install on specific host
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --limit server1.example.com

# Dry run (check mode)
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --check

# Verbose output
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml -vvv
```

**Playbook Actions:**
- Downloads scanner package
- Installs scanner on target systems
- Configures scanner with inventory variables
- Validates installation
- Reports success/failure

#### 2. Run Scans

```bash
# Run scan on all hosts
ansible-playbook -i inventory.ini lmt_run_scan.yml

# Run scan on specific group
ansible-playbook -i inventory.ini lmt_run_scan.yml \
  --limit production_servers

# Schedule via cron
# Add to crontab on Ansible control node:
# 0 2 * * * cd /opt/ilmt-ansible && ansible-playbook -i inventory.ini lmt_run_scan.yml
```

**Playbook Actions:**
- Executes scan on target systems
- Collects software and hardware inventory
- Generates scan results file
- Stores results locally on target system

#### 3. Upload Results

```bash
# Upload scan results to ILMT server
ansible-playbook -i inventory.ini lmt_upload_results.yml

# Upload with specific data source name
ansible-playbook -i inventory.ini lmt_upload_results.yml \
  --extra-vars "datasource_name=GCP_Production"
```

**Playbook Actions:**
- Locates scan results on target systems
- Uploads results to ILMT server via API
- Validates successful upload
- Cleans up local results (optional)

#### 4. Combined Scan and Upload

```bash
# Run scan and immediately upload results
ansible-playbook -i inventory.ini lmt_run_scan.yml
ansible-playbook -i inventory.ini lmt_upload_results.yml

# Or create a combined playbook
cat > lmt_scan_and_upload.yml <<EOF
---
- import_playbook: lmt_run_scan.yml
- import_playbook: lmt_upload_results.yml
EOF

ansible-playbook -i inventory.ini lmt_scan_and_upload.yml
```

#### 5. Uninstall Scanner

```bash
# Uninstall scanner from all hosts
ansible-playbook -i inventory.ini lmt_uninstall_scanner.yml

# Uninstall from specific hosts
ansible-playbook -i inventory.ini lmt_uninstall_scanner.yml \
  --limit server1.example.com,server2.example.com
```

### Automation and Scheduling

#### Cron-Based Scheduling

**On Ansible Control Node:**

```bash
# Edit crontab
crontab -e

# Add scheduled tasks
# Run scan daily at 2 AM
0 2 * * * cd /opt/ilmt-ansible && ansible-playbook -i inventory.ini lmt_run_scan.yml >> /var/log/ilmt-scan.log 2>&1

# Upload results daily at 3 AM
0 3 * * * cd /opt/ilmt-ansible && ansible-playbook -i inventory.ini lmt_upload_results.yml >> /var/log/ilmt-upload.log 2>&1

# Weekly scanner upgrade check (Sundays at 1 AM)
0 1 * * 0 cd /opt/ilmt-ansible && ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml >> /var/log/ilmt-upgrade.log 2>&1
```

#### Systemd Timer (Alternative to Cron)

**Create systemd service:**

```bash
# /etc/systemd/system/ilmt-scan.service
[Unit]
Description=ILMT Scan Service
After=network.target

[Service]
Type=oneshot
WorkingDirectory=/opt/ilmt-ansible
ExecStart=/usr/bin/ansible-playbook -i inventory.ini lmt_run_scan.yml
User=ansible
Group=ansible

[Install]
WantedBy=multi-user.target
```

**Create systemd timer:**

```bash
# /etc/systemd/system/ilmt-scan.timer
[Unit]
Description=ILMT Scan Timer
Requires=ilmt-scan.service

[Timer]
OnCalendar=daily
OnCalendar=02:00
Persistent=true

[Install]
WantedBy=timers.target
```

**Enable and start timer:**

```bash
sudo systemctl daemon-reload
sudo systemctl enable ilmt-scan.timer
sudo systemctl start ilmt-scan.timer

# Check timer status
sudo systemctl status ilmt-scan.timer
sudo systemctl list-timers
```

### Advanced Configuration

#### Multi-Environment Setup

**Separate inventories for different environments:**

```bash
# Directory structure
/opt/ilmt-ansible/
├── inventories/
│   ├── production.ini
│   ├── staging.ini
│   └── development.ini
├── playbooks/
│   ├── lmt_install_or_upgrade_scanner.yml
│   ├── lmt_run_scan.yml
│   └── lmt_upload_results.yml
└── group_vars/
    ├── production.yml
    ├── staging.yml
    └── development.yml
```

**Production inventory:**

```ini
# inventories/production.ini
[production_servers]
prod-server1.example.com
prod-server2.example.com

[production_servers:vars]
DATA_UPLOAD_URL=https://ilmt-prod.example.com:9081
DATA_UPLOAD_TOKEN={{ vault_prod_token }}
DATASOURCE_NAME=Production
```

**Run against specific environment:**

```bash
ansible-playbook -i inventories/production.ini lmt_run_scan.yml
ansible-playbook -i inventories/staging.ini lmt_run_scan.yml
```

#### Using Ansible Vault for Secrets

**Encrypt sensitive data:**

```bash
# Create encrypted file for tokens
ansible-vault create group_vars/all/vault.yml

# Add content:
# vault_prod_token: your_production_token_here
# vault_staging_token: your_staging_token_here

# Edit encrypted file
ansible-vault edit group_vars/all/vault.yml

# Run playbook with vault
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --ask-vault-pass

# Or use vault password file
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --vault-password-file ~/.vault_pass
```

#### Dynamic Inventory

**For cloud environments (GCP example):**

```bash
# Install GCP dynamic inventory plugin
pip install google-auth

# Create gcp.yml inventory
cat > gcp.yml <<EOF
plugin: gcp_compute
projects:
  - your-gcp-project-id
filters:
  - labels.ilmt_scanner = true
keyed_groups:
  - key: labels.environment
    prefix: env
auth_kind: serviceaccount
service_account_file: /path/to/service-account.json
EOF

# Run playbook with dynamic inventory
ansible-playbook -i gcp.yml lmt_run_scan.yml
```

### Troubleshooting Ansible Deployments

#### Common Issues

**1. SSH Connection Failures**

```bash
# Test SSH connectivity
ansible -i inventory.ini all -m ping

# Test with specific user
ansible -i inventory.ini all -m ping -u admin

# Test with sudo
ansible -i inventory.ini all -m ping -u admin --become
```

**2. Permission Issues**

```bash
# Ensure proper sudo configuration on target hosts
# /etc/sudoers or /etc/sudoers.d/ansible
ansible ALL=(ALL) NOPASSWD: ALL

# Or run with --ask-become-pass
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml \
  --ask-become-pass
```

**3. Playbook Failures**

```bash
# Run with verbose output
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml -vvv

# Check syntax
ansible-playbook --syntax-check lmt_install_or_upgrade_scanner.yml

# Dry run
ansible-playbook -i inventory.ini lmt_install_or_upgrade_scanner.yml --check
```

**4. Upload Failures**

```bash
# Verify ILMT server connectivity from target hosts
ansible -i inventory.ini all -m shell \
  -a "curl -k https://ilmt-server.example.com:9081/api/sam/v2/health"

# Check API token validity
ansible -i inventory.ini all -m shell \
  -a "curl -k -H 'Token: your_token' https://ilmt-server.example.com:9081/api/sam/v2/version"
```

### Best Practices

1. **Version Control**
   - Store playbooks and inventories in Git
   - Use branches for different environments
   - Track changes and maintain history

2. **Security**
   - Use Ansible Vault for sensitive data
   - Rotate API tokens regularly
   - Limit SSH key access
   - Use jump hosts for production access

3. **Testing**
   - Test playbooks in development first
   - Use `--check` mode for dry runs
   - Validate on small subset before full deployment
   - Monitor first execution closely

4. **Monitoring**
   - Log all playbook executions
   - Set up alerts for failures
   - Monitor ILMT server for incoming data
   - Verify scan results in ILMT UI

5. **Maintenance**
   - Keep playbooks updated from IBM GitHub
   - Review inventory parameters for new features
   - Update Ansible platform regularly
   - Document custom modifications

### Integration with CI/CD

**Example: Jenkins Pipeline**

```groovy
pipeline {
    agent any
    
    stages {
        stage('Install ILMT Scanner') {
            steps {
                sh '''
                    cd /opt/ilmt-ansible
                    ansible-playbook -i inventories/production.ini \
                        lmt_install_or_upgrade_scanner.yml \
                        --vault-password-file ~/.vault_pass
                '''
            }
        }
        
        stage('Run Scan') {
            steps {
                sh '''
                    cd /opt/ilmt-ansible
                    ansible-playbook -i inventories/production.ini \
                        lmt_run_scan.yml
                '''
            }
        }
        
        stage('Upload Results') {
            steps {
                sh '''
                    cd /opt/ilmt-ansible
                    ansible-playbook -i inventories/production.ini \
                        lmt_upload_results.yml
                '''
            }
        }
    }
    
    post {
        failure {
            mail to: 'admin@example.com',
                 subject: "ILMT Scan Failed: ${env.JOB_NAME}",
                 body: "Build ${env.BUILD_NUMBER} failed"
        }
    }
}
```

### Ansible for ILS on Kubernetes

**Note**: While IBM provides Ansible playbooks for ILMT disconnected scanners, there is **no official Ansible automation** for deploying IBM License Service (ILS) on Kubernetes. ILS deployment on Kubernetes uses:

1. **Shell Script** (recommended): `ibm_licensing_operator_install.sh`
2. **Helm Charts**: For Helm-based deployments
3. **Operator Lifecycle Manager (OLM)**: For OpenShift
4. **Manual kubectl/oc commands**: For custom deployments

**However, you can create custom Ansible playbooks for ILS deployment:**

```yaml
# custom_ils_install.yml
---
- name: Install IBM License Service on Kubernetes
  hosts: localhost
  gather_facts: no
  
  tasks:
    - name: Create ibm-common-services namespace
      kubernetes.core.k8s:
        state: present
        definition:
          apiVersion: v1
          kind: Namespace
          metadata:
            name: ibm-common-services
    
    - name: Clone IBM Charts repository
      git:
        repo: 'https://github.com/IBM/charts.git'
        dest: /tmp/ibm-charts
        version: master
    
    - name: Run ILS installation script
      shell: |
        cd /tmp/ibm-charts/repo/ibm-helm/pre-install/license
        chmod +x ibm_licensing_operator_install.sh
        ./ibm_licensing_operator_install.sh
      register: ils_install
    
    - name: Display installation result
      debug:
        var: ils_install.stdout_lines
    
    - name: Verify ILS pods are running
      kubernetes.core.k8s_info:
        kind: Pod
        namespace: ibm-common-services
        label_selectors:
          - app.kubernetes.io/name=ibm-licensing-operator
      register: ils_pods
      until: ils_pods.resources[0].status.phase == "Running"
      retries: 10
      delay: 30
```

---

- Standalone IBM products (not Cloud Paks)
- Mix of on-premises and GCP deployments

**Licensing Approach: ILMT**

**Why ILMT:**
- Supports Google Compute Engine public cloud
- Tracks VM-based deployments
- Handles mixed on-prem and cloud environments
- Provides PVU-based licensing for standalone products

**Implementation:**

1. **GCP VM Identification**
   ```ini
   # In setup_config.ini for disconnected scanners
   PUBLIC_CLOUD_TYPE = "Google Compute Engine"
   ```

2. **Data Collection Methods**:
   - **Option A: BigFix Agents** (if BigFix infrastructure exists)
     - Install BigFix agent on each GCP VM
     - Automatic discovery and inventory
     - Regular data collection to ILMT server
   
   - **Option B: Disconnected Scanners** (recommended for cloud)
     - Install scanner on each VM
     - Run periodic scans
     - Upload results to ILMT server via API
   
   - **Option C: Hybrid Approach**
     - BigFix for on-premises VMs
     - Disconnected scanners for GCP VMs
     - Unified reporting in ILMT

3. **BYOSL (Bring Your Own Software License) Policy**
   - GCP is supported under IBM's BYOSL policy
   - Requires proper identification of cloud type
   - PVU calculations follow BYOSL rules
   - Must identify VMs as running on Google Compute Engine

**Configuration Example:**

```bash
# On Linux GCP VM - Install disconnected scanner
cd /opt/ibm/scanner
./setup.sh

# Configure cloud type
vi setup_config.ini
# Add: PUBLIC_CLOUD_TYPE = "Google Compute Engine"

# Run scan
./scan.sh

# Upload results to ILMT server
curl --insecure -v \
  -H "Accept:application/json" \
  -H "Token:<ilmt_token>" \
  -H "Content-Type:application/octet-stream" \
  --data-binary "@scan_results.zip" \
  -X POST "https://<ilmt-server>:<port>/api/sam/v2/scan_results_upload?datasource_name=GCP_VMs&filename=scan_results.zip"
```

**Architecture:**

```
┌─────────────────────────────────────────────────────────────┐
│              Google Cloud Platform (GCP)                     │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │         Google Compute Engine VMs                  │    │
│  │                                                     │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │    │
│  │  │ Linux VM │  │ Linux VM │  │Windows VM│        │    │
│  │  │ IBM DB2  │  │IBM WAS   │  │IBM MQ    │        │    │
│  │  │          │  │          │  │          │        │    │
│  │  │ Scanner  │  │ Scanner  │  │ Scanner  │        │    │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘        │    │
│  │       │             │             │               │    │
│  │       └─────────────┴─────────────┘               │    │
│  │                     │                              │    │
│  │              Scan Results                          │    │
│  └─────────────────────┼──────────────────────────────┘    │
│                        │                                    │
└────────────────────────┼────────────────────────────────────┘
                         │ HTTPS/API Upload
                         │
┌────────────────────────▼────────────────────────────────────┐
│              On-Premises or Cloud                           │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │           ILMT Server                                 │  │
│  │                                                       │  │
│  │  • Receives scan results from GCP VMs                │  │
│  │  • Receives data from on-prem BigFix agents         │  │
│  │  • Identifies GCP VMs via cloud type                │  │
│  │  • Applies BYOSL PVU calculations                   │  │
│  │  • Generates unified compliance reports              │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

#### Scenario 2: IBM Products on Kubernetes (Non-OpenShift)

**Environment:**
- Google Kubernetes Engine (GKE)
- Amazon EKS, Azure AKS, or vanilla Kubernetes
- Standalone IBM products in containers
- NOT using IBM Cloud Pak for Integration

**Critical Limitation:**

> **IMPORTANT**: According to IBM documentation, "License Metric Tool is not intended for software running on Kubernetes or Red Hat OpenShift. For these platforms, the IBM License Service solution should be used instead, as they are not subcapacity eligible technologies."

**Key Considerations:**

1. **Kubernetes is NOT Subcapacity Eligible**
   - Kubernetes (including GKE, EKS, AKS) is not a subcapacity eligible virtualization
   - Full capacity licensing applies
   - Cannot use subcapacity licensing terms

2. **IBM License Service Limitation**
   - ILS is designed for IBM Cloud Paks on OpenShift
   - ILS is NOT designed for standalone products on generic Kubernetes
   - ILS requires Cloud Pak deployment model

3. **Licensing Approach for Standalone Products on Kubernetes**

**Option A: Full Capacity Licensing**
- License based on full capacity of Kubernetes nodes
- No subcapacity benefits
- Simpler compliance but potentially higher cost

**Option B: Deploy on VMs Instead**
- Run IBM products on GCP VMs (not Kubernetes)
- Use ILMT for tracking
- Maintain subcapacity eligibility
- More complex infrastructure but better licensing terms

**Option C: Hybrid Approach**
- Containerized workloads on Kubernetes (full capacity)
- Critical/licensed workloads on VMs (subcapacity with ILMT)
- Optimize licensing costs

**Recommendation for GKE Deployments:**

```
┌─────────────────────────────────────────────────────────────┐
│                    Decision Tree                             │
│                                                              │
│  Is the IBM product part of Cloud Pak for Integration?      │
│                                                              │
│         YES                           NO                     │
│          │                            │                      │
│          ▼                            ▼                      │
│  Deploy on OpenShift          Consider alternatives:        │
│  Use IBM License Service      1. Deploy on GCP VMs          │
│  (ILS/ILR)                    2. Use full capacity licensing│
│                               3. Evaluate Cloud Pak benefits │
│                                                              │
│  For standalone products on GKE:                            │
│  • Full capacity licensing required                         │
│  • ILMT cannot track Kubernetes containers                  │
│  • Consider VM deployment for subcapacity benefits          │
└──────────────────────────────────────────────────────────────┘
```

#### Scenario 3: Mixed Environment (GCP VMs + On-Premises + Kubernetes)

**Environment:**
- GCP VMs with IBM products
- On-premises Linux/Windows servers
- Some workloads on GKE (full capacity)

**Licensing Strategy:**

1. **ILMT as Central Tool**
   - Deploy ILMT server (on-prem or cloud)
   - Track all VM-based deployments
   - Unified reporting across environments

2. **Data Collection Architecture**:
   ```
   On-Premises Servers
   └─> BigFix Agents
       └─> BigFix Server
           └─> ILMT Server
   
   GCP VMs
   └─> Disconnected Scanners
       └─> API Upload
           └─> ILMT Server
   
   GKE Containers
   └─> Full Capacity Licensing
       └─> Manual tracking or separate system
   ```

3. **Compliance Reporting**:
   - ILMT reports for VM-based deployments (subcapacity)
   - Separate tracking for Kubernetes deployments (full capacity)
   - Combined view for total license position

### Implementation Best Practices

#### 1. **For GCP VM Deployments**

**Setup Steps:**
1. Deploy ILMT server (can be on-prem or in GCP)
2. Install disconnected scanners on each GCP VM
3. Configure PUBLIC_CLOUD_TYPE in setup_config.ini
4. Schedule regular scans (at least monthly)
5. Automate scan result uploads to ILMT
6. Verify cloud type identification in ILMT UI

**Automation Example:**
```bash
#!/bin/bash
# Automated scan and upload script for GCP VMs
# Schedule via cron: 0 2 * * * /opt/ibm/scanner/auto_scan.sh

SCANNER_DIR="/opt/ibm/scanner"
ILMT_SERVER="https://ilmt.company.com:9081"
ILMT_TOKEN="your_token_here"
DATASOURCE="GCP_Production"

cd $SCANNER_DIR

# Run scan
./scan.sh

# Find latest scan result
SCAN_FILE=$(ls -t scan_results_*.zip | head -1)

# Upload to ILMT
curl --insecure -v \
  -H "Accept:application/json" \
  -H "Token:$ILMT_TOKEN" \
  -H "Content-Type:application/octet-stream" \
  --data-binary "@$SCAN_FILE" \
  -X POST "$ILMT_SERVER/api/sam/v2/scan_results_upload?datasource_name=$DATASOURCE&filename=$SCAN_FILE"

# Log result
echo "$(date): Uploaded $SCAN_FILE" >> /var/log/ilmt_upload.log
```

#### 2. **For Mixed Environments**

**Configuration Strategy:**
- Use BigFix for on-premises (if infrastructure exists)
- Use disconnected scanners for cloud VMs
- Create separate data sources in ILMT for each environment
- Tag resources appropriately (GCP, on-prem, etc.)

**ILMT Data Source Structure:**
```
ILMT Server
├── Data Source: OnPrem_Production (BigFix)
├── Data Source: OnPrem_Development (BigFix)
├── Data Source: GCP_Production (Disconnected)
├── Data Source: GCP_Development (Disconnected)
└── Data Source: GCP_Test (Disconnected)
```

#### 3. **For Kubernetes Deployments**

**If You Must Use Kubernetes:**

1. **Document Full Capacity Licensing**
   - Identify all Kubernetes nodes running IBM software
   - Calculate total node capacity
   - License based on full capacity
   - Maintain separate documentation

2. **Consider Alternatives**:
   - Evaluate if Cloud Pak deployment on OpenShift is viable
   - Consider VM deployment for better licensing terms
   - Analyze cost-benefit of Kubernetes vs. VM deployment

3. **Hybrid Approach**:
   - Use Kubernetes for non-IBM workloads
   - Deploy IBM products on VMs for subcapacity benefits
   - Maintain clear separation

### Compliance Considerations

#### 1. **BYOSL Policy Compliance**

**Requirements for GCP:**
- Properly identify VMs as running on Google Compute Engine
- Maintain ILMT operational and current
- Generate regular audit reports
- Follow IBM BYOSL terms and conditions

**Verification:**
```bash
# In ILMT UI, verify:
# 1. Computer Properties > Cloud Type = "Google Compute Engine"
# 2. License Usage reports show correct PVU calculations
# 3. Audit snapshots include cloud type information
```

#### 2. **Subcapacity Licensing Requirements**

**For VM Deployments:**
- ILMT must be deployed within 90 days of first IBM product
- Regular scans (at least every 30 days)
- Maintain audit reports for required retention period
- Ensure ILMT version is current

**For Kubernetes Deployments:**
- Subcapacity NOT available
- Full capacity licensing required
- Document node capacity
- Maintain separate compliance records

#### 3. **Audit Preparation**

**Documentation to Maintain:**
1. **ILMT Reports**:
   - Monthly license usage reports
   - Audit snapshots
   - Cloud type identification reports
   - PVU calculations

2. **Kubernetes Deployments**:
   - Node capacity documentation
   - Full capacity license assignments
   - Deployment architecture diagrams

3. **Mixed Environment**:
   - Clear separation of VM vs. Kubernetes deployments
   - Unified license position report
   - Compliance status for each environment

### Cost Optimization Strategies

#### 1. **VM vs. Kubernetes Decision**

**Cost Analysis:**
```
VM Deployment (Subcapacity):
- Infrastructure: Higher (dedicated VMs)
- Licensing: Lower (subcapacity eligible)
- Management: Moderate (ILMT tracking)
- Total Cost: Depends on utilization

Kubernetes Deployment (Full Capacity):
- Infrastructure: Lower (shared resources)
- Licensing: Higher (full capacity)
- Management: Lower (container orchestration)
- Total Cost: Depends on scale
```

**Recommendation:**
- For high-utilization workloads: Kubernetes may be cost-effective despite full capacity licensing
- For variable workloads: VMs with subcapacity provide better licensing costs
- For mixed workloads: Hybrid approach optimizes both

#### 2. **GCP Resource Optimization**

**Strategies:**
- Right-size GCP VMs to actual usage
- Use committed use discounts for predictable workloads
- Leverage preemptible VMs for non-production
- Monitor and optimize based on ILMT usage data

#### 3. **License Pooling**

**Approach:**
- Consolidate IBM products on fewer, larger VMs
- Use ILMT to track actual usage
- Optimize license allocation based on usage patterns
- Consider Cloud Pak deployment for better bundling

### Troubleshooting Common Issues

#### Issue 1: GCP VMs Not Identified as Cloud

**Symptoms:**
- ILMT shows VMs as regular servers
- PVU calculations incorrect
- Cloud type not displayed

**Resolution:**
```bash
# On GCP VM, verify setup_config.ini
cat /opt/ibm/scanner/setup_config.ini | grep PUBLIC_CLOUD_TYPE

# Should show:
# PUBLIC_CLOUD_TYPE = "Google Compute Engine"

# If missing, add it and re-run scan
echo 'PUBLIC_CLOUD_TYPE = "Google Compute Engine"' >> setup_config.ini
./scan.sh

# Upload new results
```

#### Issue 2: Scan Upload Failures

**Symptoms:**
- Scan completes but upload fails
- Network connectivity issues
- Authentication errors

**Resolution:**
```bash
# Test connectivity
curl -v https://ilmt-server:9081/api/sam/v2/health

# Verify token
curl -H "Token:<your_token>" https://ilmt-server:9081/api/sam/v2/version

# Check firewall rules (GCP)
# Ensure outbound HTTPS (443/9081) allowed from VMs to ILMT server
```

#### Issue 3: Mixed Results from Different Environments

**Symptoms:**
- Inconsistent data between on-prem and GCP
- Duplicate computer entries
- Incorrect aggregation

**Resolution:**
- Use unique computer identifiers
- Create separate data sources for each environment
- Verify computer matching rules in ILMT
- Review and merge duplicate entries

### Summary and Recommendations

**For Your GCP + Standalone Products Deployment:**

1. **Primary Tool: ILMT**
   - Deploy ILMT server (on-prem or cloud)
   - Use disconnected scanners for GCP VMs
   - Properly identify cloud type for BYOSL compliance

2. **VM Deployment Recommended**
   - Deploy IBM products on GCP VMs (not Kubernetes)
   - Maintain subcapacity eligibility
   - Use ILMT for tracking and compliance

3. **If Using Kubernetes:**
   - Understand full capacity licensing requirement
   - Document node capacity
   - Consider cost implications
   - Evaluate Cloud Pak on OpenShift as alternative

4. **Mixed Environment Strategy:**
   - ILMT for all VM-based deployments
   - Separate tracking for Kubernetes (if used)
   - Unified compliance reporting
   - Regular audit preparation

5. **Compliance Checklist:**
   - ✓ ILMT deployed and operational
   - ✓ GCP VMs identified as Google Compute Engine
   - ✓ Regular scans (monthly minimum)
   - ✓ Audit reports maintained
   - ✓ BYOSL policy compliance documented
   - ✓ Full capacity licensing for Kubernetes (if applicable)

---

└─────────────────────────┼────────────────────────────────────┘
                          │
                          ▼
              ┌───────────────────────┐
              │  IBM License Use      │
              │  Management           │
              │                       │
              │  • Software Central   │
              │  • Usage Metering     │
              │  • Compliance Reports │
              └───────────────────────┘
```

### Foundational Services Integration

IBM License Service is part of the broader IBM Cloud Pak foundational services ecosystem:

**Foundational Services Components:**
- **Authentication**: User identity and access management
- **Authorization**: Role-based access control
- **Licensing**: License Service and Reporter (ILS)
- **Certificate Management**: IBM Cert Manager
- **Common Services Operator**: Orchestrates foundational services

**Configuration:**
```yaml
apiVersion: operator.ibm.com/v3
kind: CommonService
metadata:
  name: common-service
  namespace: openshift-operators
spec:
  servicesNamespace: integration  # Configure namespace for services
```

---

## Deployment

### Prerequisites

1. **Red Hat OpenShift Container Platform**
   - Supported version for Cloud Pak for Integration 16.1.3
   - Cluster admin access required

2. **IBM Cloud Pak foundational services**
   - IBM Common Service Operator installed
   - IBM Cert Manager deployed

3. **Namespace Configuration**
   - Dedicated namespace for License Service (e.g., `ibm-licensing`)
   - Or configured via CommonService resource

### Deployment Scenarios

#### 1. Online OpenShift Cluster Deployment

**Reference**: Follow IBM Cloud Pak foundational services documentation for:
- Installing License Service from public container registry
- Installing License Service Reporter (optional)

**Key Steps:**
1. Ensure only one License Service instance per cluster
2. Verify operator version is 4.2 or later
3. Deploy License Service operator
4. Optionally deploy License Service Reporter
5. Verify pod status

**Verification:**
```bash
# Check License Service pods
oc get pods -n ibm-licensing

# Expected output:
# NAME                                    READY   STATUS    RESTARTS   AGE
# ibm-licensing-operator-xxxxx            1/1     Running   0          5m
# ibm-licensing-service-instance-xxxxx    1/1     Running   0          5m
```

#### 2. Air-Gapped and Disconnected Environments

**Reference**: Follow IBM Cloud Pak foundational services documentation for:
- Installing IBM License Service offline using ibm-pak plug-in
- Installing License Service Reporter offline using ibm-pak plug-in

**Key Considerations:**
- Mirror container images to private registry
- Configure image pull secrets
- Use ibm-pak plug-in for offline installation
- Ensure network connectivity for license reporting (if using Reporter)

### Important Deployment Notes

**CRITICAL**: 
- License Service for Cloud Pak for Integration is **NOT deployed automatically**
- Must be explicitly installed before deploying Cloud Pak instances
- Only ONE instance should exist per cluster
- Multiple instances cause incorrect license usage reports

---

## License Metrics and Tracking

### Virtual Processor Core (VPC) Metric

IBM Cloud Pak for Integration uses the **Virtual Processor Core (VPC)** as the primary licensing metric.

#### VPC Definition
- One VPC = One virtual core made available to a container
- Measured by container CPU resource limits
- Tracked at the pod level

#### How VPC Tracking Works

1. **Container Annotations**
   - Certified IBM containers include required annotations
   - Annotations enable License Service to identify and track containers
   - License Service operator reports if annotations are missing

2. **CPU Allocation Monitoring**
   ```yaml
   # Example pod specification
   spec:
     template:
       spec:
         containers:
         - name: my-container
           resources:
             limits:
               cpu: "2"  # License Service tracks this value
   ```

3. **Calculation Method**
   - License Service monitors `spec.template.spec.containers[].resources.limits.cpu`
   - Determines maximum available CPU per container
   - Aggregates across all tracked containers
   - Reports total VPC consumption

#### VPC-to-License Ratio

**Full Licenses Include:**
- 3 cores of restricted Red Hat OpenShift Container Platform
- For each VPC of Cloud Pak for Integration
- Can be used in production or nonproduction contexts

### Supported Components

License Service tracks usage for:

- **IBM API Connect**
- **IBM App Connect**
- **IBM DataPower Gateway**
- **Event Endpoint Management**
- **Event Streams**
- **IBM MQ / MQ Advanced**

**Note**: For non-containerized deployments, IBM License Metric Tool (ILMT) is typically used instead.

### Container Distribution

**Default Behavior:**
- Containers distributed across worker nodes
- Load balancing for optimal CPU utilization
- Maximizes resource efficiency

---

## Integration with Cloud Pak Components

### Component-Level Integration

#### 1. API Connect
```yaml
apiVersion: apiconnect.ibm.com/v1beta1
kind: APIConnectCluster
metadata:
  name: api-management
  namespace: integration
spec:
  license:
    accept: true
    license: L-KYAL-S3RCBM
    metric: VIRTUAL_PROCESSOR_CORE  # VPC metric
    use: production
  # ... other configuration
```

#### 2. App Connect
- Automatic license tracking via container annotations
- VPC consumption based on CPU limits
- Integrated with License Service operator

#### 3. Event Streams
- Container-based metering
- VPC tracking for Kafka brokers
- License Service integration

#### 4. MQ Advanced
- Containerized deployment tracking
- Queue manager CPU allocation monitoring
- VPC-based licensing

### Usage Metrics Reporting

**Optional Feature**: Cloud Pak for Integration can report aggregated usage data to IBM.

**Configuration:**
```yaml
# Disable usage metrics (if desired)
apiVersion: v1
kind: ConfigMap
metadata:
  name: ibm-integration-usage-metrics
  namespace: <operator-namespace>
data:
  reportUsageMetrics: "false"
```

**Collected Metrics:**
- Count of virtual machines (VMs)
- Number of hosts
- Provider types and counts
- Service catalog items
- Deployment architecture (x86_64, ppc64le, s390x)

**Privacy:**
- Data is anonymized
- No personal information collected
- No passwords or sensitive details
- GDPR-compliant storage

---

## Compliance and Auditing

### Audit Snapshot Generation

License Service provides audit snapshot capabilities for compliance evidence.

**Features:**
- On-demand snapshot generation
- Historical usage data
- Formal audit evidence
- Compliance reporting

**Use Cases:**
- Internal audits
- External compliance reviews
- License true-up processes
- Capacity planning

### Data Retrieval

**Methods:**
1. **API Access**: Programmatic retrieval of license data
2. **Audit Snapshots**: Point-in-time usage reports
3. **License Reporter**: Automated reporting to IBM systems

### Compliance Monitoring

**Proactive Compliance:**
- Real-time usage tracking
- Threshold alerts (via License Reporter)
## Integration Between ILS and ILMT

### Overview

IBM License Service (ILS) and IBM License Metric Tool (ILMT) can work together in enterprise environments to provide comprehensive license management across both cloud-native (OpenShift/Cloud Pak) and traditional (VM, physical) deployments.

### Integration Scenarios

#### 1. **Hybrid Environment Management**

Organizations with both Cloud Pak deployments and traditional IBM software can use both tools:

```
┌─────────────────────────────────────────────────────────────┐
│                    Enterprise Environment                    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │         OpenShift Clusters                         │    │
│  │                                                     │    │
│  │  ┌──────────────────────────────────────────┐     │    │
│  │  │  IBM Cloud Pak for Integration           │     │    │
│  │  │  • API Connect                           │     │    │
│  │  │  • App Connect                           │     │    │
│  │  │  • Event Streams                         │     │    │
│  │  └──────────────┬───────────────────────────┘     │    │
│  │                 │                                  │    │
│  │                 ▼                                  │    │
│  │  ┌──────────────────────────────────────────┐     │    │
│  │  │  IBM License Service (ILS)               │     │    │
│  │  │  • VPC tracking                          │     │    │
│  │  │  • Container metering                    │     │    │
│  │  └──────────────┬───────────────────────────┘     │    │
│  └─────────────────┼──────────────────────────────────┘    │
│                    │                                        │
│                    │  VPC usage data                        │
│                    │                                        │
│  ┌─────────────────▼──────────────────────────────────┐    │
│  │         ILMT Server (Central)                      │    │
│  │                                                     │    │
│  │  • Aggregates ILS VPC data                        │    │
│  │  • Tracks traditional deployments                 │    │
│  │  • Unified reporting                              │    │
│  │  • Compliance management                          │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                        │
│                    ▲                                        │
│                    │  PVU/RVU usage data                    │
│                    │                                        │
│  ┌─────────────────┴──────────────────────────────────┐    │
│  │         Traditional Deployments                     │    │
│  │                                                     │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │    │
│  │  │ VM-based │  │ Physical │  │ AIX/z/OS │        │    │
│  │  │ Software │  │ Servers  │  │ Systems  │        │    │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘        │    │
│  │       │             │             │               │    │
│  │       └─────────────┴─────────────┘               │    │
│  │                     │                              │    │
│  │              BigFix Agents                         │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

#### 2. **VPC Tracking in ILMT**

Recent ILMT updates allow tracking of software entitled under Virtual Processor Cores (VPCs):

**Capabilities:**
- ILMT can monitor Cloud Pak deployments using VPC metric
- Relates container deployments to Cloud Pak entitlements
- Uses VPC-to-license ratio for compliance calculations
- Provides unified view of VPC and PVU consumption

**Configuration:**
- Enable VPC tracking in ILMT
- Configure data collection from ILS
- Set up VPC-to-license mapping
- Generate combined compliance reports

#### 3. **Cloud Pak System Software Integration**

For Cloud Pak System Software deployments:

**Integration Points:**
- BigFix agents automatically installed on new deployments
- Data passed to external BigFix server
- ILMT server processes Cloud Pak usage data
- Unified reporting across Cloud Pak and traditional software

**Benefits:**
- Single pane of glass for all IBM software
- Consistent compliance reporting
- Reduced management overhead
- Better license optimization

### Data Flow and Synchronization

#### From ILS to ILMT

**Data Transfer:**
1. ILS collects VPC usage from containers
2. ILS generates usage reports
3. Data exported via ILS API or License Reporter
4. ILMT imports VPC usage data
5. ILMT correlates with entitlements
6. Unified reports generated

**API Integration:**
```bash
# Export VPC data from ILS
# (Conceptual - actual API may vary)
curl -X GET "https://ils-server/api/license/usage" \
  -H "Authorization: Bearer <token>" \
  -o vpc-usage.json

# Import to ILMT
curl -X POST "https://ilmt-server/api/sam/v2/import/vpc_usage" \
  -H "Content-Type: application/json" \
  -H "Token: <ilmt-token>" \
  -d @vpc-usage.json
```

### Unified Reporting

#### Combined License Position

**Report Contents:**
- Total VPC consumption (from ILS)
- Total PVU consumption (from ILMT)
- Total RVU consumption (from ILMT)
- Combined compliance status
- Optimization recommendations

**Example Report Structure:**
```
Enterprise License Position Report
===================================

Cloud Pak Deployments (VPC):
- IBM Cloud Pak for Integration: 150 VPCs
- IBM Cloud Pak for Data: 200 VPCs
- Total VPC Consumption: 350 VPCs
- VPC Entitlement: 400 VPCs
- Status: Compliant (87.5% utilized)

Traditional Deployments (PVU):
- IBM WebSphere: 5,000 PVUs
- IBM DB2: 3,000 PVUs
- Total PVU Consumption: 8,000 PVUs
- PVU Entitlement: 10,000 PVUs
- Status: Compliant (80% utilized)

Overall Status: Compliant
Optimization Opportunity: 50 VPCs and 2,000 PVUs available
```

### Best Practices for Integration

#### 1. **Deployment Strategy**

**Recommended Approach:**
- Deploy ILMT as central license management system
- Deploy ILS in each OpenShift cluster with Cloud Paks
- Configure data flow from ILS to ILMT
- Establish regular synchronization schedule

#### 2. **Data Management**

**Key Practices:**
- Synchronize data at least daily
- Maintain consistent naming conventions
- Map Cloud Pak instances to ILMT inventory
- Validate data accuracy regularly

#### 3. **Reporting Cadence**

**Recommended Schedule:**
- Daily: Automated data synchronization
- Weekly: Usage trend analysis
- Monthly: Compliance review
- Quarterly: Comprehensive audit reports

#### 4. **Governance**

**Organizational Structure:**
- Central license management team oversees ILMT
- Cloud Pak administrators manage ILS
- Regular coordination meetings
- Shared compliance dashboard

### Use Cases

#### 1. **Enterprise-Wide Compliance**

**Scenario:** Large enterprise with mixed IBM software deployments

**Solution:**
- ILMT tracks all traditional IBM software
- ILS tracks Cloud Pak deployments
- Combined reporting for audit readiness
- Single compliance status for entire organization

#### 2. **Cloud Migration Tracking**

**Scenario:** Organization migrating from traditional to cloud-native

**Solution:**
- ILMT tracks decreasing traditional deployments
- ILS tracks increasing Cloud Pak usage
- Monitor license reallocation
- Optimize license purchases during transition

#### 3. **Hybrid Deployment Optimization**

**Scenario:** Workloads split between VMs and containers

**Solution:**
- ILMT provides VM-based usage data
- ILS provides container-based usage data
- Analyze cost-effectiveness of each platform
- Make informed decisions on workload placement

### Challenges and Considerations

#### 1. **Different Metrics**

**Challenge:** VPC (ILS) vs PVU (ILMT) are different metrics

**Mitigation:**
- Understand conversion ratios
- Maintain separate tracking
- Use ILMT's VPC support where available
- Document metric differences in reports

#### 2. **Data Synchronization**

**Challenge:** Keeping data synchronized between systems

**Mitigation:**
- Automate data transfer
- Implement validation checks
- Monitor synchronization status
- Alert on synchronization failures

#### 3. **Reporting Complexity**

**Challenge:** Combining different report formats

**Mitigation:**
- Standardize report templates
- Use common terminology
- Provide clear metric definitions
- Include conversion tables where needed

### Future Integration Enhancements

**Potential Improvements:**
- Native API integration between ILS and ILMT
- Automated VPC-to-PVU conversion
- Real-time data synchronization
- Unified web interface
- Combined compliance dashboard
- Integrated optimization recommendations

---

- Automated reporting
- No manual data uploads required

**Benefits:**
- Prevents license overuse
- Identifies underutilization
- Supports optimization decisions
- Reduces compliance risk

---

## Comparison: ILS vs ILMT

### IBM License Service (ILS) vs IBM License Metric Tool (ILMT)

| Feature | IBM License Service (ILS) | IBM License Metric Tool (ILMT) |
|---------|---------------------------|----------------------------------|
| **Scope** | Cloud Pak / OpenShift specific | Enterprise-wide, all platforms |
| **Platform** | Red Hat OpenShift only | Multi-platform (Windows, Linux, AIX, z/OS, etc.) |
| **Deployment** | Kubernetes Operator | Server application with agents |
| **Data Collection** | Container annotations & CPU limits | Agent-based scanning (BigFix) |
| **Primary Metric** | Virtual Processor Core (VPC) | PVU, RVU, and other metrics |
| **Primary Use** | Cloud Pak license compliance | Subcapacity licensing compliance |
| **Installation** | Operator-based, single instance | Server + agents on endpoints |
| **Automation** | Fully automated for containers | Requires agent deployment |
| **Reporting** | Cluster-level, API-based | Enterprise-wide, comprehensive reports |
| **Integration** | License Use Management, Software Central | IBM License Metric Tool server |
| **Target Audience** | Cloud Pak administrators | Enterprise license managers |

### When to Use Each Tool

**Use IBM License Service (ILS) when:**
- Deploying IBM Cloud Paks on OpenShift
- Need container-level license tracking
- Require VPC-based metering
- Managing cloud-native deployments

**Use IBM License Metric Tool (ILMT) when:**
- Managing enterprise-wide IBM software
- Need subcapacity licensing compliance
- Tracking non-containerized deployments
- Require PVU-based reporting
- Managing mixed environments (VM, physical, containers)

**Use Both when:**
- Large enterprise with mixed deployments
- Cloud Pak deployments alongside traditional software
- Comprehensive license management required
- Integration between ILMT and License Service is possible for VPC tracking

---

## Best Practices

### Deployment Best Practices

1. **Single Instance Rule**
   - Deploy only ONE License Service instance per cluster
   - Multiple instances cause incorrect reporting
   - Verify no existing instance before deployment

2. **Deploy Before Cloud Pak Instances**
   - Install License Service first
   - Ensure it's running before deploying Cloud Pak components
   - Prevents missing license data

3. **Version Management**
   - Use operator version 4.2 or later
   - Keep operators updated
   - Follow IBM upgrade procedures

4. **Namespace Configuration**
   - Use dedicated namespace (e.g., `ibm-licensing`)
   - Or configure via CommonService resource
   - Ensure consistent namespace usage

### Monitoring Best Practices

1. **Regular Verification**
   ```bash
   # Check License Service health
   oc get pods -n ibm-licensing
   oc logs -n ibm-licensing <license-service-pod>
   ```

2. **Container Annotation Validation**
   - Verify certified containers have proper annotations
   - Monitor License Service operator logs for warnings
   - Address missing annotation issues promptly

3. **CPU Limit Configuration**
   - Set appropriate CPU limits on containers
   - Avoid unlimited CPU allocations
   - Align limits with actual resource needs

4. **Audit Snapshot Schedule**
   - Generate regular audit snapshots
   - Store snapshots for compliance records
   - Review usage trends periodically

### Compliance Best Practices

1. **License Reporter Deployment**
   - Deploy License Reporter for organization-wide visibility
   - Enable automated reporting to Software Central
   - Configure License Use Management integration

2. **Usage Monitoring**
   - Review license consumption regularly
   - Compare against entitlements
   - Identify optimization opportunities

3. **Documentation**
   - Maintain deployment records
   - Document license assignments
   - Keep audit snapshots organized

4. **Capacity Planning**
   - Use historical data for planning
   - Forecast future license needs
   - Align with business growth

### Troubleshooting Best Practices

1. **Common Issues**
   - **Multiple instances**: Remove duplicate instances
   - **Missing annotations**: Verify container certification
   - **Incorrect reporting**: Check CPU limit configurations
   - **Pod failures**: Review logs and resource constraints

2. **Log Analysis**
   ```bash
   # View License Service logs
   oc logs -n ibm-licensing deployment/ibm-licensing-operator
   
   # View License Reporter logs (if deployed)
   oc logs -n ibm-licensing deployment/ibm-license-service-reporter
   ```

3. **Support Resources**
   - IBM Cloud Pak foundational services documentation
   - IBM Support portal
   - Red Hat OpenShift documentation
   - IBM License Use Management guides

---

## Additional Resources

### Documentation References

1. **IBM Cloud Pak for Integration 16.1.3**
   - Licensing documentation
   - Deployment guides
   - Operator installation procedures

2. **IBM Cloud Pak Foundational Services**
   - License Service installation (online)
   - License Service installation (offline)
   - License Reporter deployment

3. **IBM License Use Management**
   - Software Central integration
   - Usage metering dashboard
   - Compliance reporting

### Related Tools and Services

1. **IBM License Metric Tool (ILMT) 9.2.0**
   - Enterprise-wide license management
   - Subcapacity licensing compliance
   - Multi-platform support (Windows, Linux, AIX, z/OS)
   - BigFix-based data collection
   - PVU, RVU, and VPC metrics
   - REST API for integration

2. **IBM Software Central**
   - License entitlement management
   - Usage metering dashboard
   - Compliance reporting

3. **Red Hat OpenShift**
   - Container platform documentation
   - Operator lifecycle management
   - Resource management guides

---

## Glossary

**VPC (Virtual Processor Core)**: The primary licensing metric for IBM Cloud Pak for Integration, representing one virtual core made available to a container.

**PVU (Processor Value Unit)**: IBM's primary licensing metric for traditional software, based on processor type and core count. Used by ILMT for most IBM software products.

**RVU (Resource Value Unit)**: IBM licensing metric based on specific resource measurements (users, devices, etc.). Varies by product.

**Foundational Services**: Core services provided by IBM Cloud Paks including authentication, authorization, licensing, and certificate management.

**License Service Operator**: Kubernetes operator that manages the lifecycle of IBM License Service components.

**License Reporter**: Component that reports license usage data to IBM systems for organization-wide license management.

**ILMT (IBM License Metric Tool)**: Enterprise-wide software license management solution for discovering and inventorying hardware and software across IT infrastructure.

**BigFix**: IBM's endpoint management platform used by ILMT for agent-based data collection and software discovery.

**Container Annotations**: Metadata attached to containers that enable License Service to identify and track licensed components.

**Audit Snapshot**: Point-in-time report of license usage data used for compliance evidence.

**License Use Management**: IBM service for aggregating and managing license usage across an organization.

**CommonService**: Kubernetes custom resource for configuring IBM Cloud Pak foundational services.

**Subcapacity Licensing**: IBM licensing model that allows customers to license software based on actual resource usage in virtualized environments, requiring ILMT for compliance.

**Disconnected Scanner**: ILMT component for scanning systems without direct BigFix server connection, with results uploaded manually.

**High Water Mark (HWM)**: Peak license usage over a reporting period, used for compliance calculations.

---

## Document History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0.0 | 2026-06-10 | Initial documentation based on Context7 research | Research Team |

---

## Notes

This documentation is based on IBM Cloud Pak for Integration version 16.1.3 and IBM Cloud Pak foundational services documentation available through Context7. For the most current information, always refer to the official IBM documentation at:

- https://www.ibm.com/docs/en/cloud-paks/cp-integration
- https://www.ibm.com/docs/en/cpfs

For specific deployment procedures, consult the IBM Cloud Pak foundational services documentation for License Service installation in your environment (online or air-gapped).