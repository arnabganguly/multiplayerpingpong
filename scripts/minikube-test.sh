#!/usr/bin/env bash
set -euo pipefail

# Configurable environment variables:
# RELEASE_NAME, NAMESPACE, IMAGE_REPOSITORY, IMAGE_TAG, CHART_PATH,
# VALUES_FILE, LOCAL_PORT, SERVICE_PORT, ROLLOUT_TIMEOUT.
RELEASE_NAME="${RELEASE_NAME:-pingpong}"
NAMESPACE="${NAMESPACE:-pingpong-local}"
IMAGE_REPOSITORY="${IMAGE_REPOSITORY:-pingpong}"
IMAGE_TAG="${IMAGE_TAG:-minikube}"
CHART_PATH="${CHART_PATH:-charts/pingpong}"
VALUES_FILE="${VALUES_FILE:-charts/pingpong/values-minikube.yaml}"
LOCAL_PORT="${LOCAL_PORT:-8080}"
SERVICE_PORT="${SERVICE_PORT:-8080}"
ROLLOUT_TIMEOUT="${ROLLOUT_TIMEOUT:-180s}"
SERVICE_NAME="${SERVICE_NAME:-${RELEASE_NAME}}"

require_command() {
  local command_name="$1"

  if ! command -v "${command_name}" >/dev/null 2>&1; then
    echo "Missing required command: ${command_name}" >&2
    echo "Install ${command_name}, then rerun this script." >&2
    exit 1
  fi
}

echo "Checking local Kubernetes tooling..."
require_command minikube
require_command docker
require_command helm
require_command kubectl

if [[ "$(minikube status --format='{{.Host}}')" != "Running" ]]; then
  echo "Minikube is not running." >&2
  echo "Start it with: minikube start" >&2
  exit 1
fi

echo "Release: ${RELEASE_NAME}"
echo "Namespace: ${NAMESPACE}"
echo "Image: ${IMAGE_REPOSITORY}:${IMAGE_TAG}"

echo "Using Minikube Docker environment..."
eval "$(minikube docker-env)"

echo "Building Docker image..."
docker build -t "${IMAGE_REPOSITORY}:${IMAGE_TAG}" -f Dockerfile .

echo "Installing Helm release..."
helm upgrade --install "${RELEASE_NAME}" "${CHART_PATH}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  -f "${VALUES_FILE}" \
  --set "fullnameOverride=${SERVICE_NAME}" \
  --set "image.repository=${IMAGE_REPOSITORY}" \
  --set "image.tag=${IMAGE_TAG}"

echo "Waiting for rollout..."
kubectl rollout status "deployment/${SERVICE_NAME}" \
  --namespace "${NAMESPACE}" \
  --timeout "${ROLLOUT_TIMEOUT}"

echo "Rollout complete."

echo "Recommended local access:"
echo "kubectl port-forward service/${SERVICE_NAME} ${LOCAL_PORT}:${SERVICE_PORT} --namespace ${NAMESPACE}"
echo "Then open: http://localhost:${LOCAL_PORT}"

if NODE_PORT="$(kubectl get service "${SERVICE_NAME}" --namespace "${NAMESPACE}" -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}' 2>/dev/null)" &&
  [[ -n "${NODE_PORT}" ]] &&
  MINIKUBE_IP="$(minikube ip 2>/dev/null)"; then
  echo "Best-effort NodePort URL: http://${MINIKUBE_IP}:${NODE_PORT}"
  echo "Note: NodePort URLs may not be reachable from the host on some Minikube drivers."
else
  echo "NodePort URL lookup failed. Use the port-forward command above." >&2
fi

echo "Uninstall:"
echo "helm uninstall ${RELEASE_NAME} --namespace ${NAMESPACE}"
