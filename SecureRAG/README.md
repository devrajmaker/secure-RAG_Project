# SecureRAG Application On AWS

## Table of Contents (required)

### Required

1. [Overview](#overview)
    - [Architecture](#architecture)
    - [Cost](#cost)
2. [Prerequisites](#prerequisites)
3. [Deployment Steps](#deployment-steps)
4. [Cleanup](#cleanup)

## Overview

Organizations implementing Retrieval Augmented Generation (RAG) applications face security challenges when handling sensitive information such as personally identifiable information (PII), protected health information (PHI), and confidential business data. Without proper security controls, organizations risk exposing sensitive information to unauthorized users, potentially resulting in regulatory violations, breach of customer trust, and reputational damage. This Guidance helps organizations implement a threat model for generative AI applications while maintaining the utility and effectiveness of RAG workflows.

This Application for Securing Sensitive Data in RAG Applications using Amazon Bedrock addresses these challenges by providing security architecture patterns that protect sensitive data throughout the RAG workflow, from ingestion to retrieval. The Guidance presents two security architecture patterns implemented with AWS services:

1. **Data Redaction at Storage Level:** A zero-trust approach that identifies and redacts sensitive data before storing it in vector databases, ensuring sensitive information is never exposed during retrieval and generation.

2. **Role-Based Access Control:** A permission-based approach that enables selective access to sensitive information based on user roles during retrieval, appropriate for environments where sensitive data needs to be accessible to authorized personnel while being protected from unauthorized access.

Both patterns are implemented using Amazon Bedrock Knowledge Bases as the foundation, complemented by security services such as Amazon Comprehend, Amazon Macie, Amazon Cognito, and Amazon Bedrock Guardrails to create a defense-in-depth security strategy.

### Architecture

This section provides a reference implementation architecture diagram for the components deployed with this Guidance.


#### Data redaction at storage level

Figures 1a and 1b show this scenario's reference architecture, illustrating how customers can safely ingest sensitive documents through automated redaction and verification processes while enabling secure, guardrail-protected access to their knowledge base. The architecture demonstrates a complete security workflow that begins with document upload and PII detection, continues through multi-layered redaction and verification mechanisms, and culminates with authenticated retrieval protected by input and output guardrails. This comprehensive approach ensures sensitive information is properly secured throughout the entire lifecycle while maintaining functional access for authorized users.

#### Architecture diagram

![Architecture](/assets/Secure-RAG-3.png)

### Cost

You are responsible for the cost of the AWS services used while running this Guidance. As of April 2025, the cost for running this Guidance with an estimated 10GB of document processing in the US East (N. Virginia) Region is approximately **$572.30 per month**.

Refer to the pricing webpage for each AWS service used in this Guidance.


### Cost table

The following table provides a smple cost breakdown for deploying this Guidance with the default parameters in the US East (N. Virginia) Region for one month.

| **AWS service** | **Dimensions** | **Cost [USD]** |
|-----------------|----------------|----------------|
| Amazon S3 | 100GB Standard Storage, various operations and data transfers | $4.30/month |
| AWS Lambda | 20,000 total invocations across functions | $2.00/month |
| Amazon DynamoDB | On-demand capacity for job tracking | $5.00/month |
| Amazon Comprehend | PII Detection & Redaction for 5,000 documents | $20.00/month |
| Amazon Macie | Sensitive Data Discovery for 100GB | $100.00/month |
| Amazon Bedrock | 10,000 Knowledge Base queries and Guardrails processing | $81.00/month |
| Amazon OpenSearch | 10GB Serverless capacity | $350.00/month |
| Amazon API Gateway | 10,000 API calls | $3.50/month |
| Amazon Cognito | 100 monthly active users | $5.50/month |
| Amazon EventBridge | 10,000 events | $1.00/month |
| **Total** | | **$572.30/month** |

## Prerequisites

Before you deploy this Guidance, ensure that you have the following:

- An [AWS account](https://aws.amazon.com/premiumsupport/knowledge-center/create-and-activate-aws-account/) with administrator permissions
- [Python](https://www.python.org/downloads/) version 3.10.16 or later installed on your local machine
- [AWS Cloud Development Kit (CDK) CLI](https://docs.aws.amazon.com/cdk/v2/guide/cli.html) version 2.1005.0 or later installed
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running (required for custom CDK constructs)
- [Amazon Macie](https://docs.aws.amazon.com/macie/latest/user/getting-started.html) enabled in your AWS account
- Model access enabled in Amazon Bedrock for:
  - Anthropic Claude (Text and Text & Vision generation models)
  - Amazon Titan Text Embedding V2 (Embedding Model)

## Deployment Steps

Before you launch the Guidance, review the cost, architecture, security, and other considerations discussed in this guide. Follow the step-by-step instructions in this section to configure and deploy the Guidance into your account.

**Time to deploy:** Approximately 45-60 minutes

### Step 1: Clone the repository and prepare the environment

1. Open a terminal window.


3. Navigate to the securing-rag-apps directory.

   ```bash
   cd SecureRAG
   ```

4. Create and activate a Python virtual environment.

   ```bash
   python -m venv .venv
   source .venv/bin/activate
   ```

5. Upgrade pip and install the required dependencies.

   ```bash
   pip install -U pip
   pip install -r requirements.txt
   ```

### Step 2: Generate synthetic data for testing

1. Generate sample data containing synthetic PII for testing purposes.

   ```bash
   python synthetic_data.py --seed 123 generate -n 10
   ```

2. Verify that the data files are created in the `data/` directory.

### Step 3: Deploy


1. Navigate to the prod directory.

   ```bash
   cd prod
   ```

2. Make the deployment script executable and run it.

   ```bash
   chmod +x run_app.sh
   ./run_app.sh
   ```

3. When prompted, set a password for the Cognito user `admin@example.com`.
4. Wait for the deployment to complete (approximately 30-45 minutes). The script will:
   - Deploy the CDK stack
   - Trigger Lambda functions
   - Monitor Amazon Comprehend and Amazon Macie job completions
   - Launch the Streamlit application

5. After deployment completes, the Streamlit app will automatically launch at <http://localhost:8501/>.
6. Log in with `admin@example.com` and the password you set earlier.
7. From the sidebar, select a model and optionally adjust parameters like temperature and top_p.
8. Test the application with sample queries such as:
   - "What medications were recommended for Chronic migraines"
   - "What is the home address of Nikhil Jayashankar"
   - "List all patients under Institution Flores Group Medical Center"

## Cleanup

You can uninstall the Guidance for Securing Sensitive Data in RAG Applications by following these steps:

### Using CDK to destroy resources

1. Navigate to the appropriate scenario directory (scenario_1 or scenario_2).
2. Change to the cdk directory.

   ```bash
   cd cdk
   ```

3. Run the CDK destroy command.

   ```bash
   cdk destroy
   ```

4. When prompted, confirm the deletion of the stack.

### Important note on resource cleanup

The `cdk destroy` command will delete all deployed resources including S3 buckets. Ensure you've saved any important data before proceeding with the cleanup.
