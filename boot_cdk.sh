#!/bin/bash

# AWS CDK Bootstrap Script
# Usage: ./cdk_bootstrap.sh <account-id> <region>

set -e

# Check if required arguments are provided
if [ $# -ne 2 ]; then
    echo "Usage: $0 <account-id> <region>"
    echo "Example: $0 123456789012 us-east-1"
    exit 1
fi

ACCOUNT_ID=$1
REGION=$2
STACK_NAME="CDKToolkit"

echo "Checking CDK bootstrap status for account $ACCOUNT_ID in region $REGION..."

# Check if the CDK bootstrap stack exists
if aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --region "$REGION" \
    --query "Stacks[0].StackStatus" \
    --output text 2>/dev/null | grep -qE "CREATE_COMPLETE|UPDATE_COMPLETE"; then
    
    echo "✓ CDK is already bootstrapped in region $REGION for account $ACCOUNT_ID"
    echo "Stack status: $(aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$REGION" --query "Stacks[0].StackStatus" --output text)"
else
    echo "CDK is not bootstrapped. Bootstrapping now..."
    cdk bootstrap aws://$ACCOUNT_ID/$REGION
    echo "✓ Bootstrap completed successfully!"
fi
