#!/bin/sh
set -eu

usage() {
  cat <<'EOF'
Usage:
  ./deploy-root-account.sh plan
  ./deploy-root-account.sh apply

Required environment variables:
  None

Optional environment variables:
  ROLE_NAME          Default: DrataAutopilotRole
EOF
}

if [ "${1:-}" = "" ]; then
  usage
  exit 1
fi

ACTION="$1"
case "$ACTION" in
  plan|apply) ;;
  *)
    usage
    exit 1
    ;;
esac

TF_STATE_BUCKET="603033204797-tf-state"
TF_LOCK_TABLE="603033204797-tf-lock"
AWS_PROFILE="Labs-Root-Administrator"
AWS_REGION="ap-southeast-2"
TF_STATE_KEY="security/drata-autopilot-role/terraform.tfstate"
DRATA_EXTERNAL_ID="5c6e3f31-9295-4753-9199-d3cfa1d6bda8"
ROLE_NAME="${ROLE_NAME:-DrataAutopilotRole}"

export AWS_PROFILE
export AWS_REGION

terraform init -reconfigure \
  -backend-config="bucket=${TF_STATE_BUCKET}" \
  -backend-config="key=${TF_STATE_KEY}" \
  -backend-config="region=${AWS_REGION}" \
  -backend-config="profile=${AWS_PROFILE}" \
  -backend-config="encrypt=true" \
  -backend-config="dynamodb_table=${TF_LOCK_TABLE}"

terraform validate

terraform "$ACTION" \
  -var="role_sts_externalid=${DRATA_EXTERNAL_ID}" \
  -var="role_name=${ROLE_NAME}"
