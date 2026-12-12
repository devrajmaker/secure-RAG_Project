#!/bin/bash

# AWS CDK Remove Script
# Usage: ./remove-cdk.sh <account-id> <region>

set -e

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Check if required arguments are provided
if [ $# -ne 2 ]; then
    echo "Usage: $0 <account-id> <region>"
    echo "Example: $0 123456789012 us-east-1"
    exit 1
fi

ACCOUNT_ID=$1
REGION=$2
STACK_NAME="CDKToolkit"

echo -e "${YELLOW}Checking CDK bootstrap status for account $ACCOUNT_ID in region $REGION...${NC}"

# Check if the CDK bootstrap stack exists
if ! aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --region "$REGION" \
    --query "Stacks[0].StackStatus" \
    --output text 2>/dev/null | grep -qE "CREATE_COMPLETE|UPDATE_COMPLETE"; then
    
    echo -e "${GREEN}CDK is not bootstrapped in region $REGION for account $ACCOUNT_ID${NC}"
    echo "Nothing to remove."
    exit 0
fi

echo -e "${RED}╔════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${RED}║                          ⚠️  WARNING  ⚠️                            ║${NC}"
echo -e "${RED}╠════════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${RED}║  Deleting the CDK Toolkit will DAMAGE other projects and services ║${NC}"
echo -e "${RED}║  built upon CDK in this account and region!                        ║${NC}"
echo -e "${RED}║                                                                    ║${NC}"
echo -e "${RED}║  This will remove:                                                 ║${NC}"
echo -e "${RED}║  - CDK staging bucket and all assets                               ║${NC}"
echo -e "${RED}║  - ECR repositories for Docker images                              ║${NC}"
echo -e "${RED}║  - IAM roles used for deployments                                  ║${NC}"
echo -e "${RED}║  - All CDK metadata and infrastructure                             ║${NC}"
echo -e "${RED}║                                                                    ║${NC}"
echo -e "${RED}║  Existing CDK stacks may fail to update or deploy!                 ║${NC}"
echo -e "${RED}╚════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Account ID: $ACCOUNT_ID${NC}"
echo -e "${YELLOW}Region: $REGION${NC}"
echo ""

# First confirmation
read -p "Do you understand the risks and want to proceed? (type 'yes' to continue): " CONFIRM1

if [ "$CONFIRM1" != "yes" ]; then
    echo "Operation cancelled."
    exit 0
fi

echo ""
echo -e "${RED}╔════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${RED}║              ⚠️  FINAL CONFIRMATION REQUIRED  ⚠️                    ║${NC}"
echo -e "${RED}╠════════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${RED}║  Are you ABSOLUTELY SURE you want to delete the CDK Toolkit?      ║${NC}"
echo -e "${RED}║  This action CANNOT be undone!                                     ║${NC}"
echo -e "${RED}╚════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Second confirmation
read -p "Type 'DELETE' in capital letters to confirm deletion: " CONFIRM2

if [ "$CONFIRM2" != "DELETE" ]; then
    echo "Operation cancelled."
    exit 0
fi

echo ""
echo -e "${YELLOW}Step 1: Emptying and deleting S3 buckets starting with 'cdk-'...${NC}"

# Find and delete all buckets starting with cdk-
CDK_BUCKETS=$(aws s3api list-buckets --query "Buckets[?starts_with(Name, 'cdk-')].Name" --output text --region "$REGION" 2>/dev/null || echo "")

if [ -n "$CDK_BUCKETS" ]; then
    for BUCKET in $CDK_BUCKETS; do
        echo "  Emptying bucket: $BUCKET"
        # Delete all versions and delete markers
        aws s3api delete-objects --bucket "$BUCKET" \
            --delete "$(aws s3api list-object-versions --bucket "$BUCKET" \
            --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}' --output json)" \
            2>/dev/null || true
        
        aws s3api delete-objects --bucket "$BUCKET" \
            --delete "$(aws s3api list-object-versions --bucket "$BUCKET" \
            --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}' --output json)" \
            2>/dev/null || true
        
        # Empty the bucket
        aws s3 rm s3://$BUCKET --recursive 2>/dev/null || true
        
        echo "  Deleting bucket: $BUCKET"
        aws s3api delete-bucket --bucket "$BUCKET" --region "$REGION" 2>/dev/null || true
    done
    echo -e "${GREEN}✓ S3 buckets cleaned up${NC}"
else
    echo "  No CDK S3 buckets found"
fi

echo ""
echo -e "${YELLOW}Step 2: Deleting ECR repositories starting with 'cdk-'...${NC}"

# Find and delete all ECR repositories starting with cdk-
CDK_REPOS=$(aws ecr describe-repositories --region "$REGION" \
    --query "repositories[?starts_with(repositoryName, 'cdk-')].repositoryName" \
    --output text 2>/dev/null || echo "")

if [ -n "$CDK_REPOS" ]; then
    for REPO in $CDK_REPOS; do
        echo "  Deleting ECR repository: $REPO"
        aws ecr delete-repository --repository-name "$REPO" --region "$REGION" --force 2>/dev/null || true
    done
    echo -e "${GREEN}✓ ECR repositories cleaned up${NC}"
else
    echo "  No CDK ECR repositories found"
fi

echo ""
echo -e "${YELLOW}Step 3: Deleting CDK Toolkit CloudFormation stack...${NC}"

# Delete the stack
aws cloudformation delete-stack \
    --stack-name "$STACK_NAME" \
    --region "$REGION"

echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"

# Wait for the stack to be deleted
aws cloudformation wait stack-delete-complete \
    --stack-name "$STACK_NAME" \
    --region "$REGION"

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            ✓ CDK Toolkit successfully removed!                     ║${NC}"
echo -e "${GREEN}╠════════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Removed from: Account $ACCOUNT_ID, Region $REGION${NC}"
echo -e "${GREEN}║  - CloudFormation stack deleted                                    ║${NC}"
echo -e "${GREEN}║  - S3 buckets (cdk-*) deleted                                      ║${NC}"
echo -e "${GREEN}║  - ECR repositories (cdk-*) deleted                                ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Note: If you need CDK again, run: cdk bootstrap aws://$ACCOUNT_ID/$REGION${NC}" or bootstrap-cdk.sh
