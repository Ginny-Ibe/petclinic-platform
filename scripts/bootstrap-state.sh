#!/usr/bin/env bash
# Creates the S3 bucket + DynamoDB table used for Terraform remote state.
# Idempotent: safe to re-run. Usage: ./bootstrap-state.sh [--region us-east-1]
set -euo pipefail

REGION="us-east-1"
if [[ "${1:-}" == "--region" ]]; then
  REGION="$2"
fi

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET="petclinic-terraform-state-${ACCOUNT_ID}"
TABLE="petclinic-terraform-locks"

echo "Region: ${REGION}"
echo "Bucket: ${BUCKET}"
echo "Table:  ${TABLE}"

if aws s3api head-bucket --bucket "${BUCKET}" --region "${REGION}" 2>/dev/null; then
  echo "S3 bucket already exists, skipping creation."
else
  if [[ "${REGION}" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}"
  else
    aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}" \
      --create-bucket-configuration LocationConstraint="${REGION}"
  fi
  aws s3api put-bucket-versioning --bucket "${BUCKET}" \
    --versioning-configuration Status=Enabled
  aws s3api put-bucket-encryption --bucket "${BUCKET}" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  aws s3api put-public-access-block --bucket "${BUCKET}" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  echo "S3 bucket created and configured."
fi

if aws dynamodb describe-table --table-name "${TABLE}" --region "${REGION}" >/dev/null 2>&1; then
  echo "DynamoDB table already exists, skipping creation."
else
  aws dynamodb create-table \
    --table-name "${TABLE}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${REGION}"
  aws dynamodb wait table-exists --table-name "${TABLE}" --region "${REGION}"
  echo "DynamoDB table created."
fi

echo "Bootstrap complete. Bucket: ${BUCKET}, Table: ${TABLE}, Region: ${REGION}"
