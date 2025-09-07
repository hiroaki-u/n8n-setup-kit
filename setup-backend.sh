#!/bin/bash

# Setup script for Terraform backend bucket
# Run this script before terraform init

PROJECT_ID="${PROJECT_ID}"
BUCKET_NAME="${TF_BACKEND_BUCKET}"
REGION="${REGION:-asia-northeast1}"

echo "🚀 Setting up Terraform backend bucket..."

# Create the bucket for Terraform state
echo "Creating Cloud Storage bucket if not exists: ${BUCKET_NAME}"
if ! gsutil ls -p ${PROJECT_ID} gs://${BUCKET_NAME}/ >/dev/null 2>&1; then
  gsutil mb -p ${PROJECT_ID} -c STANDARD -l ${REGION} gs://${BUCKET_NAME}/
else
  echo "Bucket already exists. Skipping creation."
fi

# Enable versioning on the bucket
echo "Enabling versioning on the bucket..."
gsutil versioning set on gs://${BUCKET_NAME}/

# Set lifecycle rule to keep only recent versions
echo "Setting lifecycle rule for old versions cleanup..."
cat > lifecycle.json << EOF
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {
          "numNewerVersions": 5
        }
      }
    ]
  }
}
EOF

gsutil lifecycle set lifecycle.json gs://${BUCKET_NAME}/
rm lifecycle.json

echo "✅ Terraform backend bucket setup complete!"
echo ""
echo "You can now run:"
echo "  task init"
echo "  task plan"
echo "  task apply"