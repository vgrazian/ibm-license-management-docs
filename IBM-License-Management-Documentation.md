# IBM License Management for Ansible-Managed Infrastructure

**Document Version**: 2.0
**Last Updated**: 2026-06-10
**Author**: Valerio Graziani, IBM Senior Solution Architect
**Contact**: valerio.graziani@it.ibm.com
**Focus**: GKE, Vanilla Kubernetes, Standalone IBM Products, Ansible Automation

---

## Executive Summary

This document provides comprehensive guidance for managing IBM software licenses in an **Ansible-managed infrastructure** with:

- **Google Kubernetes Engine (GKE)** clusters
- **Vanilla Kubernetes** clusters  
- **Standalone IBM products in containers** (not using IBM Cloud Paks)
- **Linux and Windows VMs** running standalone IBM products
- **Ansible automation** for deployment and management (no BigFix)

### Key Components

| Component | Purpose | Deployment Target | Automation |
|-----------|---------|-------------------|------------|
| **IBM License Service (ILS)** | Track VPC usage in Kubernetes | GKE, Vanilla K8s clusters | Ansible + kubectl |
| **IBM License Reporter (ILR)** | Aggregate and report to IBM | Single instance (K8s or VM) | Ansible + kubectl |
| **ILMT Disconnected Scanners** | Track PVU usage on VMs | Linux/Windows VMs | Ansible (official playbooks) |


## Assumptions and Customer Responsibilities

This document assumes the following conditions and defines critical customer responsibilities for IBM license compliance:

### Infrastructure Assumptions

1. **Ansible Infrastructure**
   - Ansible control node is properly configured and accessible
   - Ansible version 2.9 or higher is installed
   - Required Ansible collections are available (kubernetes.core, google.cloud, community.general)
   - SSH/WinRM connectivity is established to all target systems

2. **Kubernetes Environment**
   - GKE and/or vanilla Kubernetes clusters are operational
   - kubectl is configured with appropriate credentials and contexts
   - Cluster admin access is available for operator deployment
   - Persistent storage is available for ILS and ILR data

3. **Virtual Machine Environment**
   - Linux VMs have Python 3.x installed
   - Windows VMs have PowerShell 5.1+ and WinRM configured
   - Network connectivity allows HTTPS communication to ILMT server (port 9081)
   - Sufficient disk space for scanner installation and scan results (minimum 1GB)

4. **ILMT Server**
   - ILMT server is installed, configured, and accessible
   - API tokens are generated and available
   - ILMT server has sufficient capacity for scan result storage
   - ILMT server version is 9.2.42 or higher (for DATA_UPLOAD_URL support)

### Critical Customer Responsibilities

#### 1. Complete Inventory Management

**RESPONSIBILITY**: The customer is responsible for ensuring that agents and services are deployed on ALL systems hosting IBM software.

**Requirements**:
- Maintain accurate and up-to-date Ansible inventory files
- Include ALL VMs running IBM software (Linux and Windows)
- Include ALL Kubernetes clusters running IBM containerized products
- Regularly audit infrastructure for new systems or clusters
- Update inventory immediately when new IBM software is deployed
- Remove decommissioned systems from inventory

**Compliance Risk**: Failure to maintain complete inventory will result in:
- Underreporting of IBM software usage
- Non-compliance with IBM license agreements
- Potential audit findings and financial penalties
- Inaccurate license consumption data

**Verification Process**:
```bash
# Monthly inventory audit
# 1. List all VMs in your infrastructure
# 2. Cross-reference with Ansible inventory
# 3. Identify any systems running IBM software not in inventory
# 4. Add missing systems immediately

# Example verification command
ansible-inventory -i inventory/production.ini --list
```

#### 2. License Reporting and Data Retention

**RESPONSIBILITY**: The customer is responsible for ensuring licensing reports are produced and stored periodically in a secure manner.

**Requirements**:
- Generate license reports at least monthly (recommended: weekly)
- Store reports in a secure, backed-up location
- Retain reports for minimum 2 years (IBM audit requirement)
- Implement automated report generation and archival
- Maintain audit trail of all license data
- Document any discrepancies or anomalies

**Compliance Risk**: Installing agents alone does NOT fulfill licensing requirements:
- Reports must be generated and reviewed regularly
- Historical data must be preserved for audit purposes
- Gaps in reporting can result in compliance violations
- IBM audits require historical license usage data

**Report Generation Schedule**:
```bash
# Weekly automated report generation (recommended)
0 2 * * 1 /opt/ibm-license-ansible/scripts/generate_weekly_report.sh

# Monthly compliance report (minimum requirement)
0 2 1 * * /opt/ibm-license-ansible/scripts/generate_monthly_report.sh

# Quarterly audit preparation
0 2 1 1,4,7,10 * /opt/ibm-license-ansible/scripts/generate_quarterly_audit_report.sh
```

**Report Storage Requirements**:
- Location: Secure file server or object storage (e.g., GCS, S3)
- Format: PDF and JSON for each report
- Naming: `ibm-license-report-YYYY-MM-DD.{pdf,json}`
- Retention: Minimum 24 months, recommended 36 months
- Backup: Daily backups with offsite replication
- Access Control: Restricted to license management team and auditors

#### 3. Continuous Monitoring and Validation

**RESPONSIBILITY**: The customer must actively monitor license data collection and validate accuracy.

**Requirements**:
- Monitor ILMT scanner execution daily
- Verify ILS data collection from all Kubernetes clusters
- Validate ILR aggregation and reporting to IBM
- Investigate and resolve any data collection failures immediately
- Perform monthly reconciliation of license usage
- Document all system changes affecting license tracking

**Monitoring Checklist**:
- [ ] Daily: Verify scanner execution on all VMs
- [ ] Daily: Check ILS pod health in all clusters
- [ ] Weekly: Review ILR aggregation logs
- [ ] Weekly: Validate data upload to IBM License Use Management
- [ ] Monthly: Generate and review comprehensive license report
- [ ] Monthly: Reconcile reported usage with actual deployments
- [ ] Quarterly: Audit inventory completeness
- [ ] Annually: Prepare for potential IBM license audit

#### 4. Change Management

**RESPONSIBILITY**: The customer must maintain license tracking during infrastructure changes.

**Requirements**:
- Update Ansible inventory before deploying new IBM software
- Deploy license agents/services as part of system provisioning
- Test license tracking in non-production environments first
- Document all changes affecting license data collection
- Maintain rollback procedures for license component updates
- Coordinate with IBM for major infrastructure changes

**Change Control Process**:
1. **Before Change**: Update inventory, test in staging
2. **During Change**: Deploy license components with application
3. **After Change**: Verify data collection, generate validation report
4. **Documentation**: Record change in license management log

#### 5. Security and Access Control

**RESPONSIBILITY**: The customer must secure license data and access credentials.

**Requirements**:
- Protect Ansible Vault passwords and API tokens
- Implement role-based access control for license systems
- Encrypt license data in transit and at rest
- Regularly rotate API tokens and credentials
- Audit access to license reports and systems
- Comply with data privacy regulations (GDPR, etc.)

#### 6. Disaster Recovery and Business Continuity

**RESPONSIBILITY**: The customer must ensure license data survives infrastructure failures.

**Requirements**:
- Backup ILMT server database regularly
- Backup ILR data and configuration
- Maintain copies of all historical license reports
- Document recovery procedures for license components
- Test disaster recovery procedures annually
- Maintain offline copies of critical license data

### Compliance Statement

**IMPORTANT**: Deploying IBM License Service, IBM License Reporter, and ILMT scanners is only the FIRST STEP in IBM license compliance. The customer must:

1. ✅ Deploy agents/services on ALL systems (complete inventory)
2. ✅ Generate reports regularly (minimum monthly)
3. ✅ Store reports securely (minimum 2 years retention)
4. ✅ Monitor data collection continuously
5. ✅ Validate accuracy of license data
6. ✅ Respond to IBM audit requests promptly

**Failure to fulfill these responsibilities may result in**:
- Non-compliance with IBM license agreements
- Financial penalties during IBM audits
- Inability to demonstrate license compliance
- Legal and contractual consequences

### Support and Escalation

For questions or issues related to license compliance:

1. **Technical Issues**: Contact Ansible administrator or IBM Support
2. **License Questions**: Contact IBM License Management team
3. **Audit Preparation**: Engage IBM Account Team and Legal
4. **Compliance Concerns**: Escalate to management immediately

---

---

## Infrastructure Overview

### Target Infrastructure

```mermaid
graph TB
    subgraph "Kubernetes Clusters"
        GKE1[GKE Cluster 1<br/>Standalone IBM Products<br/>ILS Instance]
        GKE2[GKE Cluster 2<br/>Standalone IBM Products<br/>ILS Instance]
        K8S1[Vanilla K8s Cluster<br/>Standalone IBM Products<br/>ILS Instance]
    end
    
    subgraph "Virtual Machines"
        LVM1[Linux VM 1<br/>IBM Product<br/>ILMT Scanner]
        LVM2[Linux VM 2<br/>IBM Product<br/>ILMT Scanner]
        WVM1[Windows VM 1<br/>IBM Product<br/>ILMT Scanner]
    end
    
    subgraph "Central Management"
        ANSIBLE[Ansible Control Node<br/>Deployment & Config]
        ILMT_SERVER[ILMT Server<br/>Scan Results Repository]
        ILR[IBM License Reporter<br/>Single Instance]
    end
    
    ANSIBLE -->|Deploy ILS| GKE1
    ANSIBLE -->|Deploy ILS| GKE2
    ANSIBLE -->|Deploy ILS| K8S1
    
    ANSIBLE -->|Deploy Scanner| LVM1
    ANSIBLE -->|Deploy Scanner| LVM2
    ANSIBLE -->|Deploy Scanner| WVM1
    
    ANSIBLE -->|Deploy ILR| ILR
    
    GKE1 -->|VPC Data| ILR
    GKE2 -->|VPC Data| ILR
    K8S1 -->|VPC Data| ILR
    
    LVM1 -->|Upload Scans| ILMT_SERVER
    LVM2 -->|Upload Scans| ILMT_SERVER
    WVM1 -->|Upload Scans| ILMT_SERVER
    
    ILMT_SERVER -->|PVU Data| ILR
    ILR -->|Consolidated Report| IBM[IBM License Use Management]
    
    style ANSIBLE fill:#ff832b,color:#000
    style ILMT_SERVER fill:#da1e28,color:#fff
    style ILR fill:#da1e28,color:#fff
    style GKE1 fill:#0f62fe,color:#fff
    style GKE2 fill:#0f62fe,color:#fff
    style K8S1 fill:#0f62fe,color:#fff
```

### Licensing Strategy by Platform

| Platform | IBM Products | License Tool | Metric | Data Collection |
|----------|--------------|--------------|--------|-----------------|
| **GKE Clusters** | Containerized standalone products | ILS | VPC | Container annotations |
| **Vanilla Kubernetes** | Containerized standalone products | ILS | VPC | Container annotations |
| **Linux VMs** | Traditional installations | ILMT Scanner | PVU | Ansible-deployed scanner |
| **Windows VMs** | Traditional installations | ILMT Scanner | PVU | Ansible-deployed scanner |


## Network Ports and Reachability Requirements

This section documents all network connectivity requirements for IBM license management components. Proper network configuration is essential for data collection, reporting, and IBM compliance uploads.

### Network Architecture Overview

```mermaid
graph TB
    subgraph "Kubernetes Clusters"
        ILS1[ILS Instance<br/>GKE Cluster 1]
        ILS2[ILS Instance<br/>GKE Cluster 2]
        ILS3[ILS Instance<br/>Vanilla K8s]
    end
    
    subgraph "Virtual Machines"
        SCANNER_L[ILMT Scanner<br/>Linux VMs]
        SCANNER_W[ILMT Scanner<br/>Windows VMs]
    end
    
    subgraph "Central Services"
        ILMT[ILMT Server<br/>Port 9081 HTTPS]
        ILR[IBM License Reporter<br/>Port 8080 HTTP]
        ANSIBLE[Ansible Control<br/>SSH/WinRM]
    end
    
    subgraph "External"
        IBM_CLOUD[IBM License Use Management<br/>cloud.ibm.com<br/>Port 443 HTTPS]
    end
    
    SCANNER_L -->|Port 9081 HTTPS| ILMT
    SCANNER_W -->|Port 9081 HTTPS| ILMT
    
    ILS1 -->|Port 8080 HTTP| ILR
    ILS2 -->|Port 8080 HTTP| ILR
    ILS3 -->|Port 8080 HTTP| ILR
    
    ILMT -->|Port 8080 HTTP| ILR
    ILR -->|Port 443 HTTPS| IBM_CLOUD
    
    ANSIBLE -->|Port 22 SSH| SCANNER_L
    ANSIBLE -->|Port 5986 WinRM| SCANNER_W
    ANSIBLE -->|Port 443 HTTPS| ILS1
    ANSIBLE -->|Port 443 HTTPS| ILS2
    ANSIBLE -->|Port 443 HTTPS| ILS3
    
    style ILMT fill:#da1e28,color:#fff
    style ILR fill:#da1e28,color:#fff
    style IBM_CLOUD fill:#0f62fe,color:#fff
    style ANSIBLE fill:#ff832b,color:#000
```

---

### 1. ILMT Server Ports

#### 1.1 Inbound Ports (ILMT Server)

| Port | Protocol | Source | Purpose | Required |
|------|----------|--------|---------|----------|
| **9081** | HTTPS | ILMT Scanners (all VMs) | Scanner data upload | YES |
| **9081** | HTTPS | ILR instance | PVU data collection | YES |
| **9081** | HTTPS | Ansible control node | API access for automation | YES |
| **9081** | HTTPS | License management team | Web UI access | YES |
| **9080** | HTTP | Internal only | HTTP redirect to HTTPS | NO |

#### 1.2 Outbound Ports (ILMT Server)

| Port | Protocol | Destination | purpose | Required |
|------|----------|-------------|---------|----------|
| **443** | HTTPS | IBM Passport Advantage | License entitlement sync | OPTIONAL |
| **443** | HTTPS | IBM Fix Central | Software catalog updates | OPTIONAL |
| **25** | SMTP | Mail server | Email notifications | OPTIONAL |

#### 1.3 ILMT Server Firewall Rules

```bash
# Example iptables rules for ILMT server (Linux)

# Allow HTTPS from scanners (replace with your scanner subnet)
iptables -A INPUT -p tcp --dport 9081 -s 10.0.0.0/8 -j ACCEPT

# Allow HTTPS from ILR
iptables -A INPUT -p tcp --dport 9081 -s <ILR_IP> -j ACCEPT

# Allow HTTPS from Ansible control node
iptables -A INPUT -p tcp --dport 9081 -s <ANSIBLE_IP> -j ACCEPT

# Allow HTTPS from license management team subnet
iptables -A INPUT -p tcp --dport 9081 -s <MGMT_SUBNET> -j ACCEPT

# Drop all other traffic to 9081
iptables -A INPUT -p tcp --dport 9081 -j DROP
```

---

### 2. ILMT Scanner Ports (VMs)

#### 2.1 Outbound Ports (ILMT Scanners)

| Port | Protocol | Destination | Purpose | Required |
|------|----------|-------------|---------|----------|
| **9081** | HTTPS | ILMT Server | Upload scan results | YES |
| **22** | SSH | Ansible control node (Linux only) | Ansible management | YES |
| **5986** | WinRM HTTPS | Ansible control node (Windows only) | Ansible management | YES |

#### 2.2 Inbound Ports (ILMT Scanners)

| Port | Protocol | Source | Purpose | Required |
|------|----------|--------|---------|----------|
| **22** | SSH | Ansible control node | Linux scanner management | YES (Linux) |
| **5986** | WinRM HTTPS | Ansible control node | Windows scanner management | YES (Windows) |
| **5985** | WinRM HTTP | Ansible control node | Windows scanner management (fallback) | OPTIONAL |

#### 2.3 Scanner Network Requirements

**Linux VMs:**
```bash
# Test connectivity to ILMT server
curl -k -I https://ilmt-server.example.com:9081/api/sam/v2/health

# Test SSH from Ansible
ssh -p 22 user@linux-vm.example.com "echo 'Connection successful'"
```

**Windows VMs:**
```powershell
# Test connectivity to ILMT server
Invoke-WebRequest -Uri "https://ilmt-server.example.com:9081/api/sam/v2/health" -UseBasicParsing

# Test WinRM from Ansible
Test-WSMan -ComputerName windows-vm.example.com -Port 5986 -UseSSL
```

---

### 3. IBM License Service (ILS) Ports

#### 3.1 Inbound Ports (ILS Instances)

| Port | Protocol | Source | Purpose | Required |
|------|----------|--------|---------|----------|
| **8080** | HTTP | ILR instance | VPC data collection | YES |
| **8080** | HTTP | Kubernetes API server | Health checks | YES |
| **8080** | HTTP | License management team | API access | YES |
| **443** | HTTPS | Ansible control node | Deployment and management | YES |

#### 3.2 Outbound Ports (ILS Instances)

| Port | Protocol | Destination | Purpose | Required |
|------|----------|-------------|---------|----------|
| **443** | HTTPS | Kubernetes API server | Pod discovery and monitoring | YES |
| **443** | HTTPS | Container registry | Image pulls (during deployment) | YES |

#### 3.3 ILS Network Configuration

**Kubernetes Service Configuration:**
```yaml
apiVersion: v1
kind: Service
metadata:
  name: ibm-licensing-service-instance
  namespace: ibm-common-services
spec:
  type: ClusterIP  # Or LoadBalancer for external access
  ports:
  - name: api
    port: 8080
    targetPort: 8080
    protocol: TCP
  selector:
    app.kubernetes.io/name: ibm-licensing-service-instance
```

**Network Policy (Optional - for enhanced security):**
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: ils-network-policy
  namespace: ibm-common-services
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: ibm-licensing-service-instance
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: ibm-license-reporter
    ports:
    - protocol: TCP
      port: 8080
  egress:
  - to:
    - namespaceSelector: {}
    ports:
    - protocol: TCP
      port: 443  # Kubernetes API
```

---

### 4. IBM License Reporter (ILR) Ports

#### 4.1 Inbound Ports (ILR Instance)

| Port | Protocol | Source | Purpose | Required |
|------|----------|--------|---------|----------|
| **8080** | HTTP | License management team | API access and reports | YES |
| **8080** | HTTP | Monitoring systems | Health checks | OPTIONAL |
| **443** | HTTPS | Ansible control node | Deployment and management | YES |

#### 4.2 Outbound Ports (ILR Instance)

| Port | Protocol | Destination | Purpose | Required |
|------|----------|-------------|---------|----------|
| **8080** | HTTP | All ILS instances | VPC data collection | YES |
| **9081** | HTTPS | ILMT Server | PVU data collection | YES |
| **443** | HTTPS | cloud.ibm.com | Upload to IBM License Use Management | YES |
| **443** | HTTPS | Kubernetes API server | Pod management | YES |

#### 4.3 ILR IBM Cloud Connectivity

**Required IBM Endpoints:**
```bash
# IBM License Use Management endpoints
# These must be reachable from ILR instance

# Primary endpoint
https://licensing.cloud.ibm.com/api/v1/upload

# Authentication endpoint
https://iam.cloud.ibm.com/identity/token

# Backup endpoint (if primary fails)
https://licensing-backup.cloud.ibm.com/api/v1/upload
```

**Test IBM Connectivity:**
```bash
# From ILR pod
kubectl exec -n ibm-license-reporter \
  $(kubectl get pod -n ibm-license-reporter -l app=ibm-license-reporter -o name) \
  -- curl -I https://licensing.cloud.ibm.com/api/v1/health

# Expected response: HTTP 200 OK
```

---

### 5. Ansible Control Node Ports

#### 5.1 Outbound Ports (Ansible Control Node)

| Port | Protocol | Destination | Purpose | Required |
|------|----------|-------------|---------|----------|
| **22** | SSH | All Linux VMs | Scanner deployment and management | YES |
| **5986** | WinRM HTTPS | All Windows VMs | Scanner deployment and management | YES |
| **443** | HTTPS | Kubernetes API servers | ILS/ILR deployment | YES |
| **9081** | HTTPS | ILMT Server | Configuration and verification | YES |
| **8080** | HTTP | ILS instances | Verification and testing | YES |
| **8080** | HTTP | ILR instance | Verification and testing | YES |

#### 5.2 Inbound Ports (Ansible Control Node)

| Port | Protocol | Source | Purpose | Required |
|------|----------|--------|---------|----------|
| **22** | SSH | Management workstations | Ansible administration | YES |
| **443** | HTTPS | Management workstations | Web-based Ansible tools (if used) | OPTIONAL |

---

### 6. Firewall Configuration Examples

#### 6.1 GCP Firewall Rules (for GKE)

```bash
#!/bin/bash
# Create GCP firewall rules for IBM license management

PROJECT_ID="your-gcp-project"
NETWORK="default"

# Allow ILR to access ILS instances
gcloud compute firewall-rules create allow-ilr-to-ils \
  --project=${PROJECT_ID} \
  --network=${NETWORK} \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:8080 \
  --source-tags=ilr-instance \
  --target-tags=ils-instance \
  --description="Allow ILR to collect data from ILS instances"

# Allow ILR to access ILMT server
gcloud compute firewall-rules create allow-ilr-to-ilmt \
  --project=${PROJECT_ID} \
  --network=${NETWORK} \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:9081 \
  --source-tags=ilr-instance \
  --target-tags=ilmt-server \
  --description="Allow ILR to collect data from ILMT server"

# Allow scanners to upload to ILMT server
gcloud compute firewall-rules create allow-scanners-to-ilmt \
  --project=${PROJECT_ID} \
  --network=${NETWORK} \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:9081 \
  --source-tags=ilmt-scanner \
  --target-tags=ilmt-server \
  --description="Allow ILMT scanners to upload scan results"

# Allow Ansible to manage VMs
gcloud compute firewall-rules create allow-ansible-ssh \
  --project=${PROJECT_ID} \
  --network=${NETWORK} \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:22,tcp:5986 \
  --source-tags=ansible-control \
  --target-tags=managed-vm \
  --description="Allow Ansible to manage VMs via SSH and WinRM"

# Allow ILR to upload to IBM Cloud
gcloud compute firewall-rules create allow-ilr-to-ibm-cloud \
  --project=${PROJECT_ID} \
  --network=${NETWORK} \
  --direction=EGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:443 \
  --destination-ranges=0.0.0.0/0 \
  --target-tags=ilr-instance \
  --description="Allow ILR to upload data to IBM Cloud"
```

#### 6.2 AWS Security Group Rules (if using AWS)

```bash
#!/bin/bash
# Create AWS security groups for IBM license management

VPC_ID="vpc-xxxxxxxxx"
REGION="us-east-1"

# Security group for ILMT server
aws ec2 create-security-group \
  --group-name ilmt-server-sg \
  --description "Security group for ILMT server" \
  --vpc-id ${VPC_ID} \
  --region ${REGION}

ILMT_SG_ID=$(aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=ilmt-server-sg" \
  --query 'SecurityGroups[0].GroupId' \
  --output text \
  --region ${REGION})

# Allow HTTPS from scanners
aws ec2 authorize-security-group-ingress \
  --group-id ${ILMT_SG_ID} \
  --protocol tcp \
  --port 9081 \
  --source-group ${SCANNER_SG_ID} \
  --region ${REGION}

# Allow HTTPS from ILR
aws ec2 authorize-security-group-ingress \
  --group-id ${ILMT_SG_ID} \
  --protocol tcp \
  --port 9081 \
  --source-group ${ILR_SG_ID} \
  --region ${REGION}

# Security group for ILR instance
aws ec2 create-security-group \
  --group-name ilr-instance-sg \
  --description "Security group for ILR instance" \
  --vpc-id ${VPC_ID} \
  --region ${REGION}

ILR_SG_ID=$(aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=ilr-instance-sg" \
  --query 'SecurityGroups[0].GroupId' \
  --output text \
  --region ${REGION})

# Allow outbound HTTPS to IBM Cloud
aws ec2 authorize-security-group-egress \
  --group-id ${ILR_SG_ID} \
  --protocol tcp \
  --port 443 \
  --cidr 0.0.0.0/0 \
  --region ${REGION}
```

---

### 7. Network Connectivity Verification

#### 7.1 Pre-Deployment Connectivity Tests

**Create verification script:**
```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/verify_network_connectivity.sh
# Verify all required network connectivity before deployment

set -e

echo "========================================="
echo "Network Connectivity Verification"
echo "========================================="

# Configuration
ILMT_SERVER="ilmt-server.example.com"
ILMT_PORT="9081"
ILR_HOST="ilr.example.com"
ILR_PORT="8080"
IBM_CLOUD="licensing.cloud.ibm.com"

# Test 1: Ansible to ILMT Server
echo "Test 1: Ansible -> ILMT Server (port ${ILMT_PORT})"
if timeout 5 bash -c "cat < /dev/null > /dev/tcp/${ILMT_SERVER}/${ILMT_PORT}"; then
  echo "  ✓ SUCCESS: Can reach ILMT server"
else
  echo "  ✗ FAILED: Cannot reach ILMT server"
  exit 1
fi

# Test 2: Ansible to ILR
echo "Test 2: Ansible -> ILR (port ${ILR_PORT})"
if timeout 5 bash -c "cat < /dev/null > /dev/tcp/${ILR_HOST}/${ILR_PORT}"; then
  echo "  ✓ SUCCESS: Can reach ILR"
else
  echo "  ✗ FAILED: Cannot reach ILR"
  exit 1
fi

# Test 3: Ansible to IBM Cloud
echo "Test 3: Ansible -> IBM Cloud (port 443)"
if curl -s -o /dev/null -w "%{http_code}" https://${IBM_CLOUD}/api/v1/health | grep -q "200\|401"; then
  echo "  ✓ SUCCESS: Can reach IBM Cloud"
else
  echo "  ✗ FAILED: Cannot reach IBM Cloud"
  exit 1
fi

# Test 4: Ansible to Linux VMs (SSH)
echo "Test 4: Ansible -> Linux VMs (SSH port 22)"
ansible -i inventory/production.ini linux_vms \
  -m ping \
  --one-line || echo "  ✗ FAILED: Cannot reach some Linux VMs"

# Test 5: Ansible to Windows VMs (WinRM)
echo "Test 5: Ansible -> Windows VMs (WinRM port 5986)"
ansible -i inventory/production.ini windows_vms \
  -m win_ping \
  --one-line || echo "  ✗ FAILED: Cannot reach some Windows VMs"

# Test 6: Ansible to Kubernetes clusters
echo "Test 6: Ansible -> Kubernetes API servers"
for CONTEXT in $(kubectl config get-contexts -o name); do
  echo "  Testing context: ${CONTEXT}"
  if kubectl --context=${CONTEXT} cluster-info > /dev/null 2>&1; then
    echo "    ✓ SUCCESS: Can reach ${CONTEXT}"
  else
    echo "    ✗ FAILED: Cannot reach ${CONTEXT}"
  fi
done

echo "========================================="
echo "Network connectivity verification complete"
echo "========================================="
```

#### 7.2 Post-Deployment Connectivity Tests

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/verify_post_deployment.sh
# Verify connectivity after deployment

set -e

echo "========================================="
echo "Post-Deployment Connectivity Verification"
echo "========================================="

# Test 1: Scanners to ILMT Server
echo "Test 1: ILMT Scanners -> ILMT Server"
ansible -i inventory/production.ini all \
  -m shell \
  -a "curl -k -I https://ilmt-server.example.com:9081/api/sam/v2/health" \
  --one-line

# Test 2: ILS to ILR
echo "Test 2: ILS Instances -> ILR"
for CONTEXT in $(kubectl config get-contexts -o name | grep -E 'gke|k8s'); do
  echo "  Testing ILS in context: ${CONTEXT}"
  ILS_POD=$(kubectl --context=${CONTEXT} get pod -n ibm-common-services \
    -l app.kubernetes.io/name=ibm-licensing-service-instance \
    -o jsonpath='{.items[0].metadata.name}')
  
  kubectl --context=${CONTEXT} exec -n ibm-common-services ${ILS_POD} -- \
    curl -s -o /dev/null -w "%{http_code}" http://ilr.example.com:8080/health
done

# Test 3: ILR to ILMT Server
echo "Test 3: ILR -> ILMT Server"
ILR_POD=$(kubectl get pod -n ibm-license-reporter \
  -l app=ibm-license-reporter \
  -o jsonpath='{.items[0].metadata.name}')

kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -k -I https://ilmt-server.example.com:9081/api/sam/v2/health

# Test 4: ILR to IBM Cloud
echo "Test 4: ILR -> IBM Cloud"
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s -o /dev/null -w "%{http_code}" https://licensing.cloud.ibm.com/api/v1/health

echo "========================================="
echo "Post-deployment verification complete"
echo "========================================="
```

---

### 8. Network Troubleshooting

#### 8.1 Common Network Issues

**Issue 1: Scanner cannot reach ILMT server**
```bash
# From scanner VM
curl -k -v https://ilmt-server.example.com:9081/api/sam/v2/health

# Check firewall rules
sudo iptables -L -n | grep 9081

# Check DNS resolution
nslookup ilmt-server.example.com

# Check routing
traceroute ilmt-server.example.com
```

**Issue 2: ILR cannot reach ILS instances**
```bash
# From ILR pod
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -v http://ils-gke-cluster-1.example.com:8080/health

# Check Kubernetes network policies
kubectl get networkpolicies -n ibm-common-services

# Check service endpoints
kubectl get endpoints -n ibm-common-services ibm-licensing-service-instance
```

**Issue 3: ILR cannot upload to IBM Cloud**
```bash
# From ILR pod
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -v https://licensing.cloud.ibm.com/api/v1/health

# Check proxy settings (if using proxy)
kubectl exec -n ibm-license-reporter ${ILR_POD} -- env | grep -i proxy

# Check DNS resolution
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  nslookup licensing.cloud.ibm.com
```

#### 8.2 Network Diagnostic Commands

```bash
# Test TCP connectivity
nc -zv <host> <port>

# Test HTTPS connectivity
curl -k -v https://<host>:<port>/

# Check listening ports
netstat -tuln | grep <port>

# Check firewall rules (Linux)
sudo iptables -L -n -v

# Check firewall rules (Windows)
netsh advfirewall firewall show rule name=all

# Trace network path
traceroute <host>
mtr <host>  # Better than traceroute

# Check DNS resolution
nslookup <host>
dig <host>
```

---

### 9. Network Security Best Practices

#### 9.1 Encryption Requirements

| Connection | Encryption | Certificate Validation | Notes |
|------------|------------|----------------------|-------|
| Scanner → ILMT | TLS 1.2+ | Recommended | Use `-k` flag only in testing |
| ILS → ILR | HTTP (internal) | N/A | Use network policies for isolation |
| ILR → ILMT | TLS 1.2+ | Recommended | Use valid certificates |
| ILR → IBM Cloud | TLS 1.2+ | REQUIRED | IBM-issued certificates |
| Ansible → VMs | SSH/WinRM TLS | REQUIRED | Use key-based auth |

#### 9.2 Network Segmentation Recommendations

```
┌─────────────────────────────────────────────────────────┐
│ Management Network (10.0.0.0/24)                        │
│ - Ansible Control Node                                  │
│ - License Management Team Workstations                  │
└─────────────────────────────────────────────────────────┘
                          │
                          ├─────────────────────────────────┐
                          │                                 │
┌─────────────────────────▼───────────┐   ┌────────────────▼──────────────┐
│ License Services Network             │   │ Application Network           │
│ (10.1.0.0/24)                       │   │ (10.2.0.0/16)                │
│ - ILMT Server                        │   │ - Linux VMs with IBM software │
│ - ILR Instance                       │   │ - Windows VMs with IBM software│
└──────────────────────────────────────┘   │ - ILMT Scanners              │
                                            └───────────────────────────────┘
                          │
                          │
┌─────────────────────────▼───────────┐
│ Kubernetes Network                   │
│ (10.3.0.0/16)                       │
│ - GKE Clusters                       │
│ - Vanilla K8s Clusters               │
│ - ILS Instances                      │
└──────────────────────────────────────┘
```

---

### 10. Port Summary Table

#### 10.1 Complete Port Matrix

| Source | Destination | Port | Protocol | Purpose | Required |
|--------|-------------|------|----------|---------|----------|
| ILMT Scanner (Linux) | ILMT Server | 9081 | HTTPS | Upload scan results | YES |
| ILMT Scanner (Windows) | ILMT Server | 9081 | HTTPS | Upload scan results | YES |
| ILS Instance | ILR | 8080 | HTTP | VPC data collection | YES |
| ILMT Server | ILR | 8080 | HTTP | PVU data collection | YES |
| ILR | IBM Cloud | 443 | HTTPS | License data upload | YES |
| Ansible | Linux VMs | 22 | SSH | Scanner deployment | YES |
| Ansible | Windows VMs | 5986 | WinRM HTTPS | Scanner deployment | YES |
| Ansible | ILMT Server | 9081 | HTTPS | Configuration | YES |
| Ansible | Kubernetes API | 443 | HTTPS | ILS/ILR deployment | YES |
| License Team | ILMT Server | 9081 | HTTPS | Web UI access | YES |
| License Team | ILR | 8080 | HTTP | Report access | YES |

#### 10.2 Minimum Required Ports

For a minimal deployment, these ports MUST be open:

**Critical Ports (Cannot function without these):**
- **9081/HTTPS**: ILMT Scanner → ILMT Server
- **8080/HTTP**: ILS → ILR
- **8080/HTTP**: ILMT → ILR
- **443/HTTPS**: ILR → IBM Cloud
- **22/SSH**: Ansible → Linux VMs
- **5986/WinRM**: Ansible → Windows VMs

**Important Ports (Needed for management):**
- **443/HTTPS**: Ansible → Kubernetes API
- **9081/HTTPS**: License Team → ILMT Server
- **8080/HTTP**: License Team → ILR

---

### 11. Network Configuration Checklist

Before deploying IBM license management components, verify:

- [ ] ILMT server port 9081 is accessible from all VMs
- [ ] ILR can reach all ILS instances on port 8080
- [ ] ILR can reach ILMT server on port 9081
- [ ] ILR can reach IBM Cloud (licensing.cloud.ibm.com) on port 443
- [ ] Ansible can SSH to all Linux VMs on port 22
- [ ] Ansible can WinRM to all Windows VMs on port 5986
- [ ] Ansible can reach Kubernetes API servers on port 443
- [ ] Firewall rules allow required traffic
- [ ] Network policies (if used) allow required traffic
- [ ] DNS resolution works for all hostnames
- [ ] TLS certificates are valid (or `-k` flag is acceptable)
- [ ] Proxy settings are configured (if required)
- [ ] Network segmentation is properly implemented
- [ ] All connectivity tests pass successfully

---

---

## Complete Ansible Deployment Guide

This section provides the complete Ansible automation for deploying all IBM license management components.

### Official IBM Resources and GitHub Repositories

| Resource | URL | Description |
|----------|-----|-------------|
| **IBM Licensing Operator** | https://github.com/IBM/ibm-licensing-operator | ILS operator source code and Kubernetes deployment |
| **IBM Charts** | https://github.com/IBM/charts | Installation scripts and Helm charts for IBM products |
| **ILMT Ansible Playbooks** | Available on GitHub (see IBM Documentation) | Official IBM Ansible playbooks for ILMT disconnected scanners |
| **ILMT Documentation** | https://www.ibm.com/docs/en/license-metric-tool/9.2.0 | Complete ILMT documentation including Ansible guides |
| **IBM Common Licensing** | https://www.ibm.com/docs/en/common-licensing | IBM License Service and licensing documentation |

**Important Notes:**
- **ILMT Ansible Playbooks**: IBM provides official Ansible playbooks for managing ILMT disconnected scanners. These playbooks are delivered with License Metric Tool and are also available on GitHub. Access instructions are in the [ILMT Ansible documentation](https://www.ibm.com/docs/en/license-metric-tool/9.2.0?topic=installing-disconnected-scanners-ansible-lite).
- **IBM Support**: While Ansible itself is open-source, the Ansible playbooks delivered with License Metric Tool are officially supported by IBM.
- **Playbook Updates**: When upgrading ILMT, download the latest playbooks from GitHub and update your playbook directory while keeping your existing inventory files.

### Directory Structure

```
/opt/ibm-license-ansible/
├── inventory/
│   ├── production.ini          # VM inventory
│   └── kubernetes.yml          # K8s cluster inventory
├── playbooks/
│   ├── deploy_ils.yml          # ILS deployment
│   ├── deploy_ilr.yml          # ILR deployment
│   └── deploy_ilmt_scanner.yml # ILMT scanner deployment
├── group_vars/
│   └── all/
│       └── vault.yml           # Encrypted secrets
└── ansible.cfg
```

### Accessing Official IBM Ansible Playbooks

#### ILMT Disconnected Scanner Playbooks

IBM provides official Ansible playbooks for managing ILMT disconnected scanners. These playbooks are:

**Location**:
- Included in the ILMT installation package
- Available on GitHub (access via IBM Documentation)
- Updated with each ILMT release

**Official Documentation**:
- [Installing with Ansible](https://www.ibm.com/docs/en/license-metric-tool/9.2.0?topic=installing-disconnected-scanners-ansible-lite)
- [Configuring Disconnected Scanners](https://www.ibm.com/docs/en/license-metric-tool/9.2.0?topic=scanner-installing-configuring-disconnected-scanners-ansible)
- [Running Scans with Ansible](https://www.ibm.com/docs/en/license-metric-tool/9.2.0?topic=lite-installing-configuring-scanner)

**Available Playbooks**:
1. `lmt_install_scanner` - Install disconnected scanner on target systems
2. `lmt_configure_scanner` - Configure scanner settings and ILMT server connection
3. `lmt_run_scan` - Execute scans on managed systems
4. `lmt_upload_results` - Upload scan results to ILMT server
5. `lmt_uninstall_scanner` - Remove scanner from systems

**How to Access**:
```bash
# Playbooks are included in ILMT installation at:
# /opt/IBM/LMT/playbooks/

# Or download from GitHub following IBM Documentation instructions
# See: https://www.ibm.com/docs/en/license-metric-tool/9.2.0?topic=installing-disconnected-scanners-ansible-lite
```

**Updating Playbooks**:
```bash
# When upgrading ILMT:
# 1. Keep your existing inventory file
# 2. Download new playbooks from GitHub
# 3. Copy to your playbook directory
# 4. Review inventory file for new parameters

# Example update process:
cd /opt/ibm-license-ansible/playbooks
cp -r /opt/IBM/LMT/playbooks/* .
# Review and merge any inventory changes
```

#### IBM License Service (ILS) Deployment

For ILS deployment on Kubernetes, use the official IBM Licensing Operator:

**GitHub Repository**: https://github.com/IBM/ibm-licensing-operator

**Deployment Methods**:
1. **Operator-based** (Recommended for production):
   ```bash
   # Using kubectl
   kubectl apply -f https://github.com/IBM/ibm-licensing-operator/releases/latest/download/ibm-licensing-operator.yaml
   ```

2. **Helm-based**:
   ```bash
   # Using Helm charts from IBM Charts repository
   helm repo add ibm-helm https://raw.githubusercontent.com/IBM/charts/master/repo/ibm-helm
   helm install ibm-licensing-operator ibm-helm/ibm-licensing-operator
   ```

3. **Ansible-automated** (Custom playbooks for GKE and Vanilla Kubernetes):

**Prerequisites**:
```bash
# Install required Ansible collections
ansible-galaxy collection install kubernetes.core
ansible-galaxy collection install google.cloud  # For GKE
```

**Complete ILS Deployment Playbook**:
```yaml
---
# /opt/ibm-license-ansible/playbooks/deploy_ils.yml
# Deploy IBM License Service to Kubernetes clusters
# Author: Valerio Graziani, IBM Senior Solution Architect

- name: Deploy IBM License Service (ILS) to Kubernetes Clusters
  hosts: localhost
  gather_facts: false
  vars:
    ils_namespace: "ibm-common-services"
    ils_operator_version: "latest"
    ils_operator_url: "https://github.com/IBM/ibm-licensing-operator/releases/latest/download"
    
  tasks:
    - name: Get list of Kubernetes contexts
      command: kubectl config get-contexts -o name
      register: k8s_contexts
      changed_when: false
    
    - name: Deploy ILS to each cluster
      include_tasks: deploy_ils_to_cluster.yml
      loop: "{{ k8s_contexts.stdout_lines }}"
      loop_control:
        loop_var: cluster_context
      when: cluster_context is match('gke-.*|k8s-.*')

# /opt/ibm-license-ansible/playbooks/deploy_ils_to_cluster.yml
---
- name: Create namespace for IBM License Service
  kubernetes.core.k8s:
    context: "{{ cluster_context }}"
    state: present
    definition:
      apiVersion: v1
      kind: Namespace
      metadata:
        name: "{{ ils_namespace }}"

- name: Deploy IBM Licensing Operator
  kubernetes.core.k8s:
    context: "{{ cluster_context }}"
    state: present
    src: "{{ ils_operator_url }}/ibm-licensing-operator.yaml"

- name: Wait for operator to be ready
  kubernetes.core.k8s_info:
    context: "{{ cluster_context }}"
    kind: Deployment
    namespace: "{{ ils_namespace }}"
    name: ibm-licensing-operator
  register: operator_deployment
  until:
    - operator_deployment.resources | length > 0
    - operator_deployment.resources[0].status.readyReplicas is defined
    - operator_deployment.resources[0].status.readyReplicas > 0
  retries: 30
  delay: 10

- name: Create IBMLicensing instance
  kubernetes.core.k8s:
    context: "{{ cluster_context }}"
    state: present
    definition:
      apiVersion: operator.ibm.com/v1alpha1
      kind: IBMLicensing
      metadata:
        name: instance
        namespace: "{{ ils_namespace }}"
      spec:
        apiSecretToken: "{{ lookup('password', '/dev/null length=32 chars=ascii_letters,digits') }}"
        datasource: datacollector
        httpsEnable: true
        instanceNamespace: "{{ ils_namespace }}"
        version: "{{ ils_operator_version }}"

- name: Wait for IBMLicensing instance to be ready
  kubernetes.core.k8s_info:
    context: "{{ cluster_context }}"
    kind: IBMLicensing
    namespace: "{{ ils_namespace }}"
    name: instance
  register: ils_instance
  until:
    - ils_instance.resources | length > 0
    - ils_instance.resources[0].status is defined
    - ils_instance.resources[0].status.conditions is defined
    - ils_instance.resources[0].status.conditions | selectattr('type', 'equalto', 'Ready') | list | length > 0
    - (ils_instance.resources[0].status.conditions | selectattr('type', 'equalto', 'Ready') | first).status == 'True'
  retries: 30
  delay: 10

- name: Get ILS service information
  kubernetes.core.k8s_info:
    context: "{{ cluster_context }}"
    kind: Service
    namespace: "{{ ils_namespace }}"
    name: ibm-licensing-service-instance
  register: ils_service

- name: Display ILS deployment information
  debug:
    msg:
      - "Cluster: {{ cluster_context }}"
      - "Namespace: {{ ils_namespace }}"
      - "Service: {{ ils_service.resources[0].metadata.name }}"
      - "ClusterIP: {{ ils_service.resources[0].spec.clusterIP }}"
      - "Ports: {{ ils_service.resources[0].spec.ports }}"

- name: Create LoadBalancer service for external access (optional)
  kubernetes.core.k8s:
    context: "{{ cluster_context }}"
    state: present
    definition:
      apiVersion: v1
      kind: Service
      metadata:
        name: ibm-licensing-service-external
        namespace: "{{ ils_namespace }}"
      spec:
        type: LoadBalancer
        selector:
          app.kubernetes.io/name: ibm-licensing-service-instance
        ports:
          - name: api
            port: 8080
            targetPort: 8080
            protocol: TCP
  when: create_external_service | default(false) | bool

- name: Get ILS API token
  kubernetes.core.k8s_info:
    context: "{{ cluster_context }}"
    kind: Secret
    namespace: "{{ ils_namespace }}"
    name: ibm-licensing-token
  register: ils_token

- name: Save ILS token to file
  copy:
    content: "{{ ils_token.resources[0].data.token | b64decode }}"
    dest: "/opt/ibm-license-ansible/tokens/ils-token-{{ cluster_context }}.txt"
    mode: '0600'
  delegate_to: localhost
```

**Inventory File Example**:
```ini
# /opt/ibm-license-ansible/inventory/kubernetes.yml
---
all:
  hosts:
    localhost:
      ansible_connection: local
      ansible_python_interpreter: /usr/bin/python3
  
  vars:
    ils_namespace: ibm-common-services
    ils_operator_version: "1.20.0"
    create_external_service: false
    
    # Cluster-specific configurations
    cluster_configs:
      gke-cluster-1:
        project: "my-gcp-project"
        zone: "us-central1-a"
        cluster_name: "production-gke-1"
      
      gke-cluster-2:
        project: "my-gcp-project"
        zone: "us-east1-b"
        cluster_name: "production-gke-2"
      
      k8s-vanilla-1:
        kubeconfig: "/home/user/.kube/config-vanilla-1"
```

**Advanced Configuration Playbook**:
```yaml
---
# /opt/ibm-license-ansible/playbooks/configure_ils_advanced.yml
# Advanced ILS configuration with custom settings

- name: Configure ILS with Advanced Settings
  hosts: localhost
  gather_facts: false
  vars:
    ils_namespace: "ibm-common-services"
    
  tasks:
    - name: Configure ILS with resource limits
      kubernetes.core.k8s:
        context: "{{ cluster_context }}"
        state: present
        definition:
          apiVersion: operator.ibm.com/v1alpha1
          kind: IBMLicensing
          metadata:
            name: instance
            namespace: "{{ ils_namespace }}"
          spec:
            apiSecretToken: "{{ ils_api_token }}"
            datasource: datacollector
            httpsEnable: true
            instanceNamespace: "{{ ils_namespace }}"
            version: "{{ ils_operator_version }}"
            
            # Resource limits
            resources:
              limits:
                cpu: "1000m"
                memory: "512Mi"
              requests:
                cpu: "200m"
                memory: "256Mi"
            
            # Storage configuration
            storage:
              size: "10Gi"
              storageClassName: "standard"
            
            # High availability
            replicas: 2
            
            # Ingress configuration
            ingressEnabled: true
            ingressOptions:
              annotations:
                kubernetes.io/ingress.class: "nginx"
                cert-manager.io/cluster-issuer: "letsencrypt-prod"
              host: "ils-{{ cluster_context }}.example.com"
              tls:
                - secretName: ils-tls-cert
                  hosts:
                    - "ils-{{ cluster_context }}.example.com"
            
            # Monitoring
            prometheusEnabled: true
            
            # Audit logging
            auditEnabled: true
            auditLogLevel: "info"

    - name: Create NetworkPolicy for ILS
      kubernetes.core.k8s:
        context: "{{ cluster_context }}"
        state: present
        definition:
          apiVersion: networking.k8s.io/v1
          kind: NetworkPolicy
          metadata:
            name: ils-network-policy
            namespace: "{{ ils_namespace }}"
          spec:
            podSelector:
              matchLabels:
                app.kubernetes.io/name: ibm-licensing-service-instance
            policyTypes:
              - Ingress
              - Egress
            ingress:
              - from:
                  - namespaceSelector:
                      matchLabels:
                        name: ibm-license-reporter
                ports:
                  - protocol: TCP
                    port: 8080
            egress:
              - to:
                  - namespaceSelector: {}
                ports:
                  - protocol: TCP
                    port: 443  # Kubernetes API
```

**Usage Examples**:
```bash
# Deploy ILS to all clusters
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/deploy_ils.yml

# Deploy to specific cluster
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/deploy_ils.yml \
  -e "cluster_context=gke-cluster-1"

# Deploy with external LoadBalancer
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/deploy_ils.yml \
  -e "create_external_service=true"

# Configure advanced settings
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/configure_ils_advanced.yml \
  -e "cluster_context=gke-cluster-1"

# Verify deployment
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/verify_ils_deployment.yml
```

**Verification Playbook**:
```yaml
---
# /opt/ibm-license-ansible/playbooks/verify_ils_deployment.yml

- name: Verify ILS Deployment
  hosts: localhost
  gather_facts: false
  vars:
    ils_namespace: "ibm-common-services"
  
  tasks:
    - name: Check ILS pods status
      kubernetes.core.k8s_info:
        context: "{{ cluster_context }}"
        kind: Pod
        namespace: "{{ ils_namespace }}"
        label_selectors:
          - app.kubernetes.io/name=ibm-licensing-service-instance
      register: ils_pods
    
    - name: Verify all pods are running
      assert:
        that:
          - ils_pods.resources | length > 0
          - ils_pods.resources | selectattr('status.phase', 'equalto', 'Running') | list | length == ils_pods.resources | length
        fail_msg: "Not all ILS pods are running"
        success_msg: "All ILS pods are running successfully"
    
    - name: Test ILS API endpoint
      uri:
        url: "http://{{ ils_service_ip }}:8080/health"
        method: GET
        status_code: 200
      register: health_check
      vars:
        ils_service_ip: "{{ (ils_pods.resources[0].status.podIP) }}"
    
    - name: Display verification results
      debug:
        msg:
          - "Cluster: {{ cluster_context }}"
          - "ILS Pods: {{ ils_pods.resources | length }}"
          - "Health Status: {{ health_check.status }}"
          - "ILS Version: {{ ils_pods.resources[0].metadata.labels['app.kubernetes.io/version'] | default('unknown') }}"
```

**Key Features of Ansible-Automated Deployment**:
- ✅ Multi-cluster deployment automation
- ✅ Idempotent operations (safe to re-run)
- ✅ Automatic token generation and storage
- ✅ Resource limits and high availability configuration
- ✅ Network policy enforcement
- ✅ Ingress and TLS configuration
- ✅ Comprehensive verification and health checks
- ✅ Support for both GKE and vanilla Kubernetes

**Official Documentation**:
- [IBM Licensing Operator GitHub](https://github.com/IBM/ibm-licensing-operator)
- [IBM Common Licensing Documentation](https://www.ibm.com/docs/en/common-licensing)

### Complete Deployment Playbooks

The following playbooks provide end-to-end automation for all components.

**Example Playbook Structure** (based on IBM official playbooks):
- Complete ILMT scanner deployment playbook with Linux and Windows support
- ILS deployment playbook for GKE and vanilla Kubernetes
- ILR deployment playbook (single instance)
- Inventory file examples
- Ansible Vault configuration
- Verification and troubleshooting procedures

---

## Key Differences from Cloud Pak Deployments

This infrastructure differs from typical IBM Cloud Pak deployments:

| Aspect | This Infrastructure | Cloud Pak Deployments |
|--------|---------------------|----------------------|
| **Kubernetes Platform** | GKE, Vanilla K8s | OpenShift Container Platform |
| **IBM Products** | Standalone containerized products | Cloud Pak bundles |
| **Agent Management** | Ansible automation | BigFix agents |
| **License Metric** | VPC (containers), PVU (VMs) | Primarily VPC |
| **Deployment Method** | Ansible + kubectl | Operators + OLM |

---

## License Metrics

### Virtual Processor Core (VPC) - For Kubernetes

**Definition**: One virtual core made available to a container.

**How It's Calculated**:
```yaml
resources:
  limits:
    cpu: "2"      # = 2 VPCs
    cpu: "2.5"    # = 3 VPCs (rounded up)
    cpu: "0.5"    # = 1 VPC (minimum)
```

### Processor Value Unit (PVU) - For VMs

**Definition**: Unit of measure based on processor technology.

**Common Values**:
- Intel Xeon: 100 PVU per core
- AMD EPYC: 100 PVU per core
- IBM Power9/10: 120 PVU per core

---

## Quick Start Guide

### 1. Deploy ILMT Scanners to VMs

```bash
cd /opt/ibm-license-ansible

# Deploy to all VMs
ansible-playbook -i inventory/production.ini \
  playbooks/deploy_ilmt_scanner.yml \
  --vault-password-file ~/.ansible_vault_pass

# Verify deployment
ansible -i inventory/production.ini all \
  -m shell -a "ls -la /opt/ibm/scanner"
```

### 2. Deploy ILS to Kubernetes Clusters

```bash
# Deploy to all clusters
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/deploy_ils.yml \
  --vault-password-file ~/.ansible_vault_pass

# Verify deployment
kubectl get pods -n ibm-common-services --all-contexts
```

### 3. Deploy ILR (Single Instance)

```bash
# Deploy ILR
ansible-playbook -i inventory/kubernetes.yml \
  playbooks/deploy_ilr.yml \
  --vault-password-file ~/.ansible_vault_pass

# Verify deployment
kubectl get pods -n ibm-license-reporter
```

---

## Maintenance Tasks

### Weekly: Update ILMT Scanners

```bash
ansible-playbook -i inventory/production.ini \
  playbooks/deploy_ilmt_scanner.yml \
  --vault-password-file ~/.ansible_vault_pass
```

### Daily: Verify Scan Execution

```bash
ansible -i inventory/production.ini all \
  -m shell -a "tail -20 /opt/ibm/scanner/scan.log"
```

### Monthly: Review License Usage

```bash
# Get consolidated report from ILR
kubectl exec -n ibm-license-reporter \
  $(kubectl get pod -n ibm-license-reporter -l app=ibm-license-reporter -o name) \
  -- curl -s http://localhost:8080/api/report/consolidated | jq .
```


## Automated Report Generation and Centralized Storage

This section provides detailed procedures for configuring periodic report generation from each license management tool and implementing centralized storage for audit readiness.

### Overview

```mermaid
graph TB
    subgraph "Data Sources"
        ILMT[ILMT Server<br/>PVU Data]
        ILS1[ILS - GKE Cluster 1<br/>VPC Data]
        ILS2[ILS - GKE Cluster 2<br/>VPC Data]
        ILS3[ILS - Vanilla K8s<br/>VPC Data]
        ILR[IBM License Reporter<br/>Consolidated Data]
    end
    
    subgraph "Report Generation"
        CRON[Cron Jobs<br/>Scheduled Tasks]
        SCRIPTS[Report Scripts<br/>Python/Bash]
    end
    
    subgraph "Central Storage"
        GCS[Google Cloud Storage<br/>gs://company-license-reports/]
        BACKUP[Backup Storage<br/>Offsite Replication]
        INDEX[Report Index<br/>Searchable Catalog]
    end
    
    subgraph "Access & Audit"
        PORTAL[Web Portal<br/>Report Browser]
        AUDIT_LOG[Audit Log<br/>Access Tracking]
        ALERTS[Alerting<br/>Missing Reports]
    end
    
    ILMT -->|API Query| SCRIPTS
    ILS1 -->|API Query| SCRIPTS
    ILS2 -->|API Query| SCRIPTS
    ILS3 -->|API Query| SCRIPTS
    ILR -->|API Query| SCRIPTS
    
    CRON -->|Trigger| SCRIPTS
    
    SCRIPTS -->|Upload| GCS
    GCS -->|Replicate| BACKUP
    GCS -->|Update| INDEX
    
    INDEX -->|Display| PORTAL
    PORTAL -->|Log Access| AUDIT_LOG
    SCRIPTS -->|Check| ALERTS
    
    style CRON fill:#ff832b,color:#000
    style GCS fill:#0f62fe,color:#fff
    style BACKUP fill:#da1e28,color:#fff
    style ALERTS fill:#da1e28,color:#fff
```

---

### 1. ILMT Server Report Generation

#### 1.1 ILMT API-Based Report Extraction

**Create Report Generation Script:**

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/generate_ilmt_report.sh
# Generate and store ILMT license reports

set -e

# Configuration
ILMT_SERVER="https://ilmt-server.example.com:9081"
ILMT_TOKEN="${ILMT_API_TOKEN}"  # From environment or vault
REPORT_DATE=$(date +%Y-%m-%d)
REPORT_DIR="/tmp/license-reports"
STORAGE_BUCKET="gs://company-license-reports"
RETENTION_DAYS=730  # 2 years

# Create report directory
mkdir -p ${REPORT_DIR}

echo "========================================="
echo "ILMT Report Generation - ${REPORT_DATE}"
echo "========================================="

# 1. Generate Software Inventory Report (JSON)
echo "Generating software inventory report..."
curl -k -H "Token: ${ILMT_TOKEN}" \
  "${ILMT_SERVER}/api/sam/v2/software_instances" \
  -o "${REPORT_DIR}/ilmt-software-inventory-${REPORT_DATE}.json"

# 2. Generate License Consumption Report (JSON)
echo "Generating license consumption report..."
curl -k -H "Token: ${ILMT_TOKEN}" \
  "${ILMT_SERVER}/api/sam/v2/license_usage" \
  -o "${REPORT_DIR}/ilmt-license-usage-${REPORT_DATE}.json"

# 3. Generate Computer Systems Report (JSON)
echo "Generating computer systems report..."
curl -k -H "Token: ${ILMT_TOKEN}" \
  "${ILMT_SERVER}/api/sam/v2/computers" \
  -o "${REPORT_DIR}/ilmt-computers-${REPORT_DATE}.json"

# 4. Generate PVU Calculation Report (JSON)
echo "Generating PVU calculation report..."
curl -k -H "Token: ${ILMT_TOKEN}" \
  "${ILMT_SERVER}/api/sam/v2/pvu_calculations" \
  -o "${REPORT_DIR}/ilmt-pvu-calculations-${REPORT_DATE}.json"

# 5. Generate PDF Report (if ILMT supports it)
echo "Generating PDF report..."
curl -k -H "Token: ${ILMT_TOKEN}" \
  -H "Accept: application/pdf" \
  "${ILMT_SERVER}/api/sam/v2/reports/license_summary" \
  -o "${REPORT_DIR}/ilmt-summary-${REPORT_DATE}.pdf"

# 6. Create consolidated report metadata
cat > "${REPORT_DIR}/ilmt-metadata-${REPORT_DATE}.json" <<EOF
{
  "report_date": "${REPORT_DATE}",
  "report_type": "ILMT",
  "source": "ILMT Server",
  "server_url": "${ILMT_SERVER}",
  "generated_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "files": [
    "ilmt-software-inventory-${REPORT_DATE}.json",
    "ilmt-license-usage-${REPORT_DATE}.json",
    "ilmt-computers-${REPORT_DATE}.json",
    "ilmt-pvu-calculations-${REPORT_DATE}.json",
    "ilmt-summary-${REPORT_DATE}.pdf"
  ]
}
EOF

# 7. Upload to central storage
echo "Uploading reports to central storage..."
gsutil -m cp -r ${REPORT_DIR}/ilmt-* ${STORAGE_BUCKET}/ilmt/${REPORT_DATE}/

# 8. Set lifecycle policy (automatic deletion after retention period)
gsutil lifecycle set - ${STORAGE_BUCKET} <<EOF
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {
          "age": ${RETENTION_DAYS},
          "matchesPrefix": ["ilmt/"]
        }
      }
    ]
  }
}
EOF

# 9. Cleanup local files
rm -rf ${REPORT_DIR}

echo "ILMT report generation complete!"
echo "Reports stored in: ${STORAGE_BUCKET}/ilmt/${REPORT_DATE}/"
```

#### 1.2 Schedule ILMT Report Generation

```bash
# Add to crontab on Ansible control node or dedicated reporting server
# /etc/cron.d/ilmt-reports

# Weekly report (every Monday at 2 AM)
0 2 * * 1 /opt/ibm-license-ansible/scripts/generate_ilmt_report.sh >> /var/log/ilmt-reports.log 2>&1

# Monthly report (1st of each month at 3 AM)
0 3 1 * * /opt/ibm-license-ansible/scripts/generate_ilmt_monthly_report.sh >> /var/log/ilmt-reports.log 2>&1

# Quarterly report (1st of Jan, Apr, Jul, Oct at 4 AM)
0 4 1 1,4,7,10 * /opt/ibm-license-ansible/scripts/generate_ilmt_quarterly_report.sh >> /var/log/ilmt-reports.log 2>&1
```

---

### 2. ILS (IBM License Service) Report Generation

#### 2.1 ILS Report Extraction Script

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/generate_ils_reports.sh
# Generate reports from all ILS instances

set -e

REPORT_DATE=$(date +%Y-%m-%d)
REPORT_DIR="/tmp/license-reports"
STORAGE_BUCKET="gs://company-license-reports"

mkdir -p ${REPORT_DIR}

echo "========================================="
echo "ILS Report Generation - ${REPORT_DATE}"
echo "========================================="

# Array of ILS instances
declare -A ILS_INSTANCES=(
  ["gke-cluster-1"]="https://ils-gke-cluster-1.example.com:8080"
  ["gke-cluster-2"]="https://ils-gke-cluster-2.example.com:8080"
  ["vanilla-k8s-1"]="https://ils-vanilla-k8s-1.example.com:8080"
)

# Process each ILS instance
for CLUSTER_NAME in "${!ILS_INSTANCES[@]}"; do
  ILS_URL="${ILS_INSTANCES[$CLUSTER_NAME]}"
  
  echo "Processing ${CLUSTER_NAME}..."
  
  # Get ILS token from Kubernetes secret
  ILS_TOKEN=$(kubectl get secret ibm-licensing-token \
    -n ibm-common-services \
    --context ${CLUSTER_NAME} \
    -o jsonpath='{.data.token}' | base64 -d)
  
  # 1. Get snapshot (current usage)
  curl -k -H "Authorization: Bearer ${ILS_TOKEN}" \
    "${ILS_URL}/snapshot?token=${ILS_TOKEN}" \
    -o "${REPORT_DIR}/ils-${CLUSTER_NAME}-snapshot-${REPORT_DATE}.json"
  
  # 2. Get products list
  curl -k -H "Authorization: Bearer ${ILS_TOKEN}" \
    "${ILS_URL}/products?token=${ILS_TOKEN}" \
    -o "${REPORT_DIR}/ils-${CLUSTER_NAME}-products-${REPORT_DATE}.json"
  
  # 3. Get audit snapshot (detailed usage)
  curl -k -H "Authorization: Bearer ${ILS_TOKEN}" \
    "${ILS_URL}/audit_snapshot?token=${ILS_TOKEN}" \
    -o "${REPORT_DIR}/ils-${CLUSTER_NAME}-audit-${REPORT_DATE}.json"
  
  # 4. Create metadata
  cat > "${REPORT_DIR}/ils-${CLUSTER_NAME}-metadata-${REPORT_DATE}.json" <<EOF
{
  "report_date": "${REPORT_DATE}",
  "report_type": "ILS",
  "cluster_name": "${CLUSTER_NAME}",
  "ils_url": "${ILS_URL}",
  "generated_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  
  echo "Completed ${CLUSTER_NAME}"
done

# Upload all ILS reports
echo "Uploading ILS reports to central storage..."
gsutil -m cp -r ${REPORT_DIR}/ils-* ${STORAGE_BUCKET}/ils/${REPORT_DATE}/

# Cleanup
rm -rf ${REPORT_DIR}

echo "ILS report generation complete!"
```

#### 2.2 Schedule ILS Report Generation

```bash
# /etc/cron.d/ils-reports

# Weekly report (every Monday at 2:30 AM)
30 2 * * 1 /opt/ibm-license-ansible/scripts/generate_ils_reports.sh >> /var/log/ils-reports.log 2>&1

# Daily snapshot (every day at 1 AM for trend analysis)
0 1 * * * /opt/ibm-license-ansible/scripts/generate_ils_daily_snapshot.sh >> /var/log/ils-reports.log 2>&1
```

---

### 3. ILR (IBM License Reporter) Report Generation

#### 3.1 ILR Consolidated Report Script

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/generate_ilr_report.sh
# Generate consolidated report from ILR

set -e

REPORT_DATE=$(date +%Y-%m-%d)
REPORT_DIR="/tmp/license-reports"
STORAGE_BUCKET="gs://company-license-reports"

mkdir -p ${REPORT_DIR}

echo "========================================="
echo "ILR Report Generation - ${REPORT_DATE}"
echo "========================================="

# Get ILR pod name
ILR_POD=$(kubectl get pod -n ibm-license-reporter \
  -l app=ibm-license-reporter \
  -o jsonpath='{.items[0].metadata.name}')

# 1. Generate consolidated report (all sources)
echo "Generating consolidated report..."
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s http://localhost:8080/api/report/consolidated \
  > "${REPORT_DIR}/ilr-consolidated-${REPORT_DATE}.json"

# 2. Generate VPC usage report
echo "Generating VPC usage report..."
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s http://localhost:8080/api/report/vpc_usage \
  > "${REPORT_DIR}/ilr-vpc-usage-${REPORT_DATE}.json"

# 3. Generate PVU usage report
echo "Generating PVU usage report..."
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s http://localhost:8080/api/report/pvu_usage \
  > "${REPORT_DIR}/ilr-pvu-usage-${REPORT_DATE}.json"

# 4. Generate product summary
echo "Generating product summary..."
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s http://localhost:8080/api/report/product_summary \
  > "${REPORT_DIR}/ilr-product-summary-${REPORT_DATE}.json"

# 5. Generate IBM upload status
echo "Checking IBM upload status..."
kubectl exec -n ibm-license-reporter ${ILR_POD} -- \
  curl -s http://localhost:8080/api/status/ibm_upload \
  > "${REPORT_DIR}/ilr-ibm-upload-status-${REPORT_DATE}.json"

# 6. Create metadata
cat > "${REPORT_DIR}/ilr-metadata-${REPORT_DATE}.json" <<EOF
{
  "report_date": "${REPORT_DATE}",
  "report_type": "ILR_CONSOLIDATED",
  "source": "IBM License Reporter",
  "generated_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "includes": {
    "ilmt_data": true,
    "ils_data": true,
    "vpc_metrics": true,
    "pvu_metrics": true
  }
}
EOF

# 7. Generate human-readable summary (PDF conversion)
echo "Generating PDF summary..."
python3 /opt/ibm-license-ansible/scripts/generate_pdf_report.py \
  --input "${REPORT_DIR}/ilr-consolidated-${REPORT_DATE}.json" \
  --output "${REPORT_DIR}/ilr-summary-${REPORT_DATE}.pdf" \
  --date "${REPORT_DATE}"

# 8. Upload to central storage
echo "Uploading ILR reports to central storage..."
gsutil -m cp -r ${REPORT_DIR}/ilr-* ${STORAGE_BUCKET}/ilr/${REPORT_DATE}/

# Cleanup
rm -rf ${REPORT_DIR}

echo "ILR report generation complete!"
```

#### 3.2 Schedule ILR Report Generation

```bash
# /etc/cron.d/ilr-reports

# Weekly consolidated report (every Monday at 3 AM)
0 3 * * 1 /opt/ibm-license-ansible/scripts/generate_ilr_report.sh >> /var/log/ilr-reports.log 2>&1

# Monthly comprehensive report (1st of each month at 4 AM)
0 4 1 * * /opt/ibm-license-ansible/scripts/generate_ilr_monthly_report.sh >> /var/log/ilr-reports.log 2>&1
```

---

### 4. Centralized Storage Architecture

#### 4.1 Google Cloud Storage Structure

```
gs://company-license-reports/
├── ilmt/
│   ├── 2026-01-01/
│   │   ├── ilmt-software-inventory-2026-01-01.json
│   │   ├── ilmt-license-usage-2026-01-01.json
│   │   ├── ilmt-computers-2026-01-01.json
│   │   ├── ilmt-pvu-calculations-2026-01-01.json
│   │   ├── ilmt-summary-2026-01-01.pdf
│   │   └── ilmt-metadata-2026-01-01.json
│   ├── 2026-01-08/
│   └── 2026-01-15/
├── ils/
│   ├── 2026-01-01/
│   │   ├── ils-gke-cluster-1-snapshot-2026-01-01.json
│   │   ├── ils-gke-cluster-1-products-2026-01-01.json
│   │   ├── ils-gke-cluster-1-audit-2026-01-01.json
│   │   ├── ils-gke-cluster-2-snapshot-2026-01-01.json
│   │   └── ils-vanilla-k8s-1-snapshot-2026-01-01.json
│   ├── 2026-01-08/
│   └── 2026-01-15/
├── ilr/
│   ├── 2026-01-01/
│   │   ├── ilr-consolidated-2026-01-01.json
│   │   ├── ilr-vpc-usage-2026-01-01.json
│   │   ├── ilr-pvu-usage-2026-01-01.json
│   │   ├── ilr-product-summary-2026-01-01.json
│   │   ├── ilr-summary-2026-01-01.pdf
│   │   └── ilr-metadata-2026-01-01.json
│   ├── 2026-01-08/
│   └── 2026-01-15/
├── audit-packages/
│   ├── 2026-Q1-audit-package.zip
│   └── 2026-Q2-audit-package.zip
└── index/
    └── report-catalog.json
```

#### 4.2 Storage Configuration Script

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/setup_central_storage.sh
# Configure Google Cloud Storage for license reports

set -e

BUCKET_NAME="company-license-reports"
PROJECT_ID="your-gcp-project-id"
LOCATION="us-central1"
RETENTION_DAYS=730  # 2 years

echo "Setting up central license report storage..."

# 1. Create bucket (if not exists)
gsutil mb -p ${PROJECT_ID} -l ${LOCATION} gs://${BUCKET_NAME}/ || true

# 2. Enable versioning
gsutil versioning set on gs://${BUCKET_NAME}/

# 3. Set lifecycle policy (auto-delete after 2 years)
cat > /tmp/lifecycle.json <<EOF
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {"age": ${RETENTION_DAYS}}
      }
    ]
  }
}
EOF

gsutil lifecycle set /tmp/lifecycle.json gs://${BUCKET_NAME}/

# 4. Set IAM permissions
# License management team - read/write
gsutil iam ch group:license-team@company.com:roles/storage.objectAdmin gs://${BUCKET_NAME}/

# Auditors - read only
gsutil iam ch group:auditors@company.com:roles/storage.objectViewer gs://${BUCKET_NAME}/

# Automated reporting service account - write only
gsutil iam ch serviceAccount:license-reporter@${PROJECT_ID}.iam.gserviceaccount.com:roles/storage.objectCreator gs://${BUCKET_NAME}/

# 5. Enable audit logging
gcloud logging sinks create license-reports-audit \
  storage.googleapis.com/${BUCKET_NAME} \
  --log-filter='resource.type="gcs_bucket" AND resource.labels.bucket_name="${BUCKET_NAME}"'

# 6. Create directory structure
gsutil -m mkdir gs://${BUCKET_NAME}/ilmt/
gsutil -m mkdir gs://${BUCKET_NAME}/ils/
gsutil -m mkdir gs://${BUCKET_NAME}/ilr/
gsutil -m mkdir gs://${BUCKET_NAME}/audit-packages/
gsutil -m mkdir gs://${BUCKET_NAME}/index/

echo "Central storage setup complete!"
echo "Bucket: gs://${BUCKET_NAME}/"
```

---

### 5. Audit Package Generation

#### 5.1 Quarterly Audit Package Script

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/generate_audit_package.sh
# Generate comprehensive audit package

set -e

QUARTER=$1  # e.g., "2026-Q1"
STORAGE_BUCKET="gs://company-license-reports"
PACKAGE_DIR="/tmp/audit-package-${QUARTER}"
PACKAGE_FILE="audit-package-${QUARTER}.zip"

echo "========================================="
echo "Generating Audit Package for ${QUARTER}"
echo "========================================="

# Create package directory
mkdir -p ${PACKAGE_DIR}/{ilmt,ils,ilr,summary}

# 1. Download all reports for the quarter
echo "Downloading ILMT reports..."
gsutil -m cp -r ${STORAGE_BUCKET}/ilmt/${QUARTER}* ${PACKAGE_DIR}/ilmt/

echo "Downloading ILS reports..."
gsutil -m cp -r ${STORAGE_BUCKET}/ils/${QUARTER}* ${PACKAGE_DIR}/ils/

echo "Downloading ILR reports..."
gsutil -m cp -r ${STORAGE_BUCKET}/ilr/${QUARTER}* ${PACKAGE_DIR}/ilr/

# 2. Generate executive summary
cat > ${PACKAGE_DIR}/summary/EXECUTIVE_SUMMARY.md <<EOF
# IBM License Audit Package - ${QUARTER}

## Package Contents

### ILMT Reports (PVU-based licensing)
- Software inventory reports
- License usage calculations
- Computer systems inventory
- PVU calculations

### ILS Reports (VPC-based licensing)
- Kubernetes cluster usage (GKE, Vanilla K8s)
- Container-level VPC consumption
- Product deployment details

### ILR Reports (Consolidated)
- Organization-wide license summary
- Combined VPC and PVU metrics
- IBM upload status and confirmations

## Compliance Statement

This package contains all license usage data for ${QUARTER} as required by IBM license agreements.

- Report Generation Date: $(date +%Y-%m-%d)
- Data Retention: 24 months minimum
- Next Audit Package: Next quarter

## Contact Information

License Management Team: license-team@company.com
IBM Account Manager: [Your IBM Account Manager]

---
Generated by: IBM License Management Automation
EOF

# 3. Create package manifest
find ${PACKAGE_DIR} -type f > ${PACKAGE_DIR}/MANIFEST.txt

# 4. Create ZIP package
echo "Creating ZIP package..."
cd /tmp
zip -r ${PACKAGE_FILE} audit-package-${QUARTER}/

# 5. Upload to central storage
echo "Uploading audit package..."
gsutil cp ${PACKAGE_FILE} ${STORAGE_BUCKET}/audit-packages/

# 6. Generate checksum
sha256sum ${PACKAGE_FILE} > ${PACKAGE_FILE}.sha256
gsutil cp ${PACKAGE_FILE}.sha256 ${STORAGE_BUCKET}/audit-packages/

# Cleanup
rm -rf ${PACKAGE_DIR} ${PACKAGE_FILE} ${PACKAGE_FILE}.sha256

echo "Audit package generation complete!"
echo "Package: ${STORAGE_BUCKET}/audit-packages/${PACKAGE_FILE}"
```

#### 5.2 Schedule Audit Package Generation

```bash
# /etc/cron.d/audit-packages

# Quarterly audit package (1st of Jan, Apr, Jul, Oct at 5 AM)
0 5 1 1,4,7,10 * /opt/ibm-license-ansible/scripts/generate_audit_package.sh $(date +%Y-Q%q) >> /var/log/audit-packages.log 2>&1
```

---

### 6. Monitoring and Alerting

#### 6.1 Report Generation Monitoring Script

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/monitor_report_generation.sh
# Monitor report generation and alert on failures

set -e

STORAGE_BUCKET="gs://company-license-reports"
ALERT_EMAIL="license-team@company.com"
TODAY=$(date +%Y-%m-%d)

echo "Monitoring report generation for ${TODAY}..."

# Check ILMT reports
ILMT_COUNT=$(gsutil ls ${STORAGE_BUCKET}/ilmt/${TODAY}/ 2>/dev/null | wc -l)
if [ ${ILMT_COUNT} -lt 5 ]; then
  echo "WARNING: ILMT reports missing or incomplete for ${TODAY}"
  mail -s "ALERT: ILMT Reports Missing - ${TODAY}" ${ALERT_EMAIL} <<EOF
ILMT reports are missing or incomplete for ${TODAY}.

Expected: 5 files
Found: ${ILMT_COUNT} files

Please investigate immediately.

Location: ${STORAGE_BUCKET}/ilmt/${TODAY}/
EOF
fi

# Check ILS reports
ILS_COUNT=$(gsutil ls ${STORAGE_BUCKET}/ils/${TODAY}/ 2>/dev/null | wc -l)
if [ ${ILS_COUNT} -lt 9 ]; then  # 3 clusters x 3 files each
  echo "WARNING: ILS reports missing or incomplete for ${TODAY}"
  mail -s "ALERT: ILS Reports Missing - ${TODAY}" ${ALERT_EMAIL} <<EOF
ILS reports are missing or incomplete for ${TODAY}.

Expected: 9 files (3 clusters x 3 reports)
Found: ${ILS_COUNT} files

Please investigate immediately.

Location: ${STORAGE_BUCKET}/ils/${TODAY}/
EOF
fi

# Check ILR reports
ILR_COUNT=$(gsutil ls ${STORAGE_BUCKET}/ilr/${TODAY}/ 2>/dev/null | wc -l)
if [ ${ILR_COUNT} -lt 6 ]; then
  echo "WARNING: ILR reports missing or incomplete for ${TODAY}"
  mail -s "ALERT: ILR Reports Missing - ${TODAY}" ${ALERT_EMAIL} <<EOF
ILR reports are missing or incomplete for ${TODAY}.

Expected: 6 files
Found: ${ILR_COUNT} files

Please investigate immediately.

Location: ${STORAGE_BUCKET}/ilr/${TODAY}/
EOF
fi

echo "Report monitoring complete."
```

#### 6.2 Schedule Monitoring

```bash
# /etc/cron.d/report-monitoring

# Check report generation daily at 6 AM (after all reports should be generated)
0 6 * * * /opt/ibm-license-ansible/scripts/monitor_report_generation.sh >> /var/log/report-monitoring.log 2>&1
```

---

### 7. Best Practices for Audit Readiness

#### 7.1 Report Retention Policy

| Report Type | Frequency | Retention Period | Storage Location |
|-------------|-----------|------------------|------------------|
| **ILMT Weekly** | Weekly | 24 months | gs://company-license-reports/ilmt/ |
| **ILS Weekly** | Weekly | 24 months | gs://company-license-reports/ils/ |
| **ILR Weekly** | Weekly | 24 months | gs://company-license-reports/ilr/ |
| **Monthly Consolidated** | Monthly | 36 months | gs://company-license-reports/ilr/ |
| **Quarterly Audit Package** | Quarterly | 36 months | gs://company-license-reports/audit-packages/ |

#### 7.2 Audit Preparation Checklist

**30 Days Before Audit:**
- [ ] Generate comprehensive audit package for requested period
- [ ] Verify all reports are present and complete
- [ ] Review for any data gaps or anomalies
- [ ] Prepare executive summary of license usage
- [ ] Document any license changes or migrations
- [ ] Verify IBM upload confirmations from ILR

**7 Days Before Audit:**
- [ ] Create read-only access for auditors
- [ ] Prepare presentation of license management processes
- [ ] Document any exceptions or special circumstances
- [ ] Verify backup copies of all reports
- [ ] Test report access and download procedures

**During Audit:**
- [ ] Provide access to central storage bucket
- [ ] Be available to explain report contents
- [ ] Document all auditor questions and responses
- [ ] Maintain audit log of all data access

**After Audit:**
- [ ] Archive audit package with auditor findings
- [ ] Document lessons learned
- [ ] Implement any recommended improvements
- [ ] Update procedures based on audit feedback

#### 7.3 Access Control for Auditors

```bash
#!/bin/bash
# /opt/ibm-license-ansible/scripts/grant_auditor_access.sh
# Grant temporary read-only access to auditors

AUDITOR_EMAIL=$1
EXPIRY_DATE=$2  # Format: YYYY-MM-DD
BUCKET_NAME="company-license-reports"

echo "Granting auditor access to ${AUDITOR_EMAIL} until ${EXPIRY_DATE}..."

# Grant read-only access
gsutil iam ch user:${AUDITOR_EMAIL}:roles/storage.objectViewer gs://${BUCKET_NAME}/

# Set expiry (requires Cloud Scheduler or manual removal)
echo "Access granted. Remember to revoke access after ${EXPIRY_DATE}"
echo "Revoke command: gsutil iam ch -d user:${AUDITOR_EMAIL}:roles/storage.objectViewer gs://${BUCKET_NAME}/"

# Log access grant
echo "$(date): Granted access to ${AUDITOR_EMAIL} until ${EXPIRY_DATE}" >> /var/log/auditor-access.log
```

---

### 8. Summary

This automated report generation and centralized storage system provides:

✅ **Automated Collection**: Scheduled report generation from ILMT, ILS, and ILR
✅ **Centralized Storage**: Single GCS bucket with organized structure
✅ **Long-term Retention**: 24-36 months retention with automatic lifecycle management
✅ **Audit Readiness**: Quarterly audit packages with comprehensive data
✅ **Monitoring**: Automated alerts for missing or incomplete reports
✅ **Access Control**: Role-based access with audit logging
✅ **Compliance**: Meets IBM audit requirements for historical data

**Key Points:**
- Reports are generated automatically on schedule (weekly/monthly/quarterly)
- All reports are stored centrally in Google Cloud Storage
- Retention policies ensure 2+ years of historical data
- Audit packages are pre-generated quarterly
- Monitoring alerts on any missing reports
- Access is controlled and logged for compliance

---

---

## Troubleshooting

### ILMT Scanner Issues

**Problem**: Scanner not uploading results

**Solution**:
```bash
# Check scanner configuration
ansible -i inventory/production.ini all \
  -m shell -a "cat /opt/ibm/scanner/setup_config.ini"

# Test connectivity to ILMT server
ansible -i inventory/production.ini all \
  -m shell -a "curl -k https://ilmt-server.example.com:9081/api/sam/v2/health"

# Manually run upload
ansible -i inventory/production.ini all \
  -m shell -a "cd /opt/ibm/scanner && ./upload.sh"
```

### ILS Issues

**Problem**: ILS not tracking container usage

**Solution**:
```bash
# Check pod annotations
kubectl get pod <pod-name> -n <namespace> -o yaml | grep -A 10 annotations

# Verify ILS instance is running
kubectl get pods -n ibm-common-services -l app.kubernetes.io/name=ibm-licensing-service-instance

# Check ILS logs
kubectl logs -n ibm-common-services -l app.kubernetes.io/name=ibm-licensing-service-instance
```

### ILR Issues

**Problem**: ILR not collecting data from ILS instances

**Solution**:
```bash
# Check ILR configuration
kubectl get configmap ilr-config -n ibm-license-reporter -o yaml

# Check ILR logs
kubectl logs -n ibm-license-reporter -l app=ibm-license-reporter

# Test connectivity from ILR to ILS
kubectl exec -n ibm-license-reporter \
  $(kubectl get pod -n ibm-license-reporter -l app=ibm-license-reporter -o name) \
  -- curl -k https://ils-gke-cluster-1.example.com:8080/health
```

---

## Summary

This focused documentation provides:

REQUIRED: Ansible-based deployment for all components
REQUIRED: GKE and vanilla Kubernetes support (not OpenShift)
REQUIRED: Standalone IBM products in containers (not Cloud Paks)
REQUIRED: ILMT disconnected scanners (not BigFix agents)
REQUIRED: Linux and Windows VM support

EXCLUDED: BigFix agent deployments
EXCLUDED: OpenShift-specific procedures
EXCLUDED: Cloud Pak integration details
EXCLUDED: Red Hat-specific configurations

For complete playbook code and detailed procedures, refer to the "Complete Ansible-Based Deployment Guide" section in the main IBM-License-Management-Tools-Documentation.md file starting at line 1500.

---

**Document Author**: Valerio Graziani, IBM Senior Solution Architect
**Contact**: valerio.graziani@it.ibm.com
**Document maintained by**: IBM License Management Team
**For questions**: Contact your IBM representative or Ansible administrator