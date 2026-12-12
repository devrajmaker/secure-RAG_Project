#!/bin/bash

set -e

cd SecureRAG

read -p "Enter your email: " email

# Change any existing email in run_app.sh to the provided email (macOS-compatible sed -i syntax)
sed -E -i '' "s/[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}/$email/g" prod/run_app.sh

# Change any existing email in the CDK stack file to the provided email
sed -E -i '' "s/[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}/$email/g" SecureRAG/prod/cdk/cdk_pii_scenario1/cdk_pii_scenario1_stack.py

echo "Starting SecureRAG setup..."

. .venv/bin/activate

cd prod

chmod +x run_app.sh

aws configure set region us-west-2

export AWS_DEFAULT_REGION=us-west-2

./run_app.sh
