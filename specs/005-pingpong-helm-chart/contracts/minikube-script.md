# Contract: scripts/minikube-test.sh

`scripts/minikube-test.sh` must provide the local end-to-end validation workflow.

## Required Behavior

1. Verify `minikube`, `docker`, `helm`, and `kubectl` are available.
2. Verify Minikube is running or print a clear instruction to start it.
3. Build the Pingpong Docker image locally for Minikube using the root `Dockerfile`.
4. Install or upgrade `charts/pingpong` with `values-minikube.yaml`.
5. Wait for the Pingpong Deployment rollout.
6. Print a local access URL.
7. Print a port-forward fallback command.
8. Print uninstall instructions.

## Configurable Environment Variables

```text
RELEASE_NAME       default: pingpong
NAMESPACE          default: pingpong-local
IMAGE_REPOSITORY   default: pingpong
IMAGE_TAG          default: minikube
CHART_PATH         default: charts/pingpong
VALUES_FILE        default: charts/pingpong/values-minikube.yaml
LOCAL_PORT         default: 8080
```

## Success Output

The script must print:

- Release name
- Namespace
- Image repository and tag
- Rollout result
- Access URL
- Port-forward fallback command
- Uninstall command

## Failure Output

Failures must include guidance for:

- Missing required command
- Minikube not running
- Docker build failure
- Helm install or upgrade failure
- Rollout timeout
- Access URL lookup failure
