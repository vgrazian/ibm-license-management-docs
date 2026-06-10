is# IBM License Service (ILS) and IBM License Reporter Documentation
## IBM Cloud Pak for Integration Context

**Document Version:** 1.0.0  
**Last Updated:** 2026-06-10  
**Author:** Research based on IBM Cloud Pak for Integration 16.1.3 Documentation  
**Source:** Context7 Documentation Analysis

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
- Automated reporting
- No manual data uploads required

**Benefits:**
- Prevents license overuse
- Identifies underutilization
- Supports optimization decisions
- Reduces compliance risk

---

## Comparison with ILMT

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

1. **IBM License Metric Tool (ILMT)**
   - Enterprise-wide license management
   - Subcapacity licensing compliance
   - Multi-platform support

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

**Foundational Services**: Core services provided by IBM Cloud Paks including authentication, authorization, licensing, and certificate management.

**License Service Operator**: Kubernetes operator that manages the lifecycle of IBM License Service components.

**License Reporter**: Component that reports license usage data to IBM systems for organization-wide license management.

**Container Annotations**: Metadata attached to containers that enable License Service to identify and track licensed components.

**Audit Snapshot**: Point-in-time report of license usage data used for compliance evidence.

**License Use Management**: IBM service for aggregating and managing license usage across an organization.

**CommonService**: Kubernetes custom resource for configuring IBM Cloud Pak foundational services.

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