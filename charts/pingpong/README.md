# Pingpong Helm Chart

This chart deploys the Pingpong web application as namespace-scoped Kubernetes resources. It supports local Minikube testing, NodePort or port-forward access, optional ingress, configurable environment values, optional secret references, health probes, resources, replica count, and HPA.

## Render And Install

```bash
helm lint charts/pingpong
helm template pingpong charts/pingpong --namespace pingpong-dev
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-dev \
  --create-namespace
```

The chart does not set `metadata.namespace` in templates. Helm places release-owned resources in the namespace supplied at install time.

## Local Values

Use development overrides for non-secret local configuration:

```bash
helm template pingpong charts/pingpong \
  --namespace pingpong-dev \
  -f charts/pingpong/values-dev.yaml
```

Override common values from the command line:

```bash
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-dev \
  --create-namespace \
  --set image.repository=registry.example.com/pingpong \
  --set image.tag=0.1.0 \
  --set service.port=8080 \
  --set replicaCount=1 \
  --set env.APP_ENV=development
```

`values.schema.json` validates image fields, service ports, NodePort range, probe settings, replica count, resource fields, and HPA settings.

## Secrets

Do not place real secret values in committed values files. Either pass secret environment values at install time from a private local file, or reference an existing Kubernetes Secret:

```bash
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-dev \
  --create-namespace \
  --set secret.existingSecret=pingpong-runtime-env
```

When `secret.existingSecret` is set, the Deployment references that Secret and the chart-managed Secret is not required.

## Minikube

Run the end-to-end local workflow:

```bash
scripts/minikube-test.sh
```

The script checks required tools, verifies Minikube is running, builds `pingpong:minikube` into Minikube's Docker daemon, installs the chart with `values-minikube.yaml`, waits for rollout, prints a recommended port-forward command, prints a best-effort NodePort URL, and prints cleanup commands.

Useful script overrides:

```bash
RELEASE_NAME=pingpong NAMESPACE=pingpong-local IMAGE_TAG=minikube scripts/minikube-test.sh
```

Manual Minikube flow:

```bash
eval "$(minikube docker-env)"
docker build -t pingpong:minikube -f Dockerfile .
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-local \
  --create-namespace \
  -f charts/pingpong/values-minikube.yaml
kubectl rollout status deployment/pingpong --namespace pingpong-local
NODE_PORT="$(kubectl get service pingpong --namespace pingpong-local -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')"
MINIKUBE_IP="$(minikube ip)"
echo "http://${MINIKUBE_IP}:${NODE_PORT}"
```

## Access

The most reliable local access path is port-forward:

```bash
kubectl port-forward service/pingpong 8080:8080 --namespace pingpong-local
```

Then open `http://localhost:8080`.

NodePort is enabled by `values-minikube.yaml`, but the Minikube node IP may not be routable from the host on some local drivers:

```bash
NODE_PORT="$(kubectl get service pingpong --namespace pingpong-local -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')"
MINIKUBE_IP="$(minikube ip)"
echo "http://${MINIKUBE_IP}:${NODE_PORT}"
```

## Ingress

Ingress is disabled by default. Render it explicitly:

```bash
helm template pingpong charts/pingpong \
  --namespace pingpong-dev \
  --set ingress.enabled=true \
  --set ingress.className=nginx \
  --set 'ingress.hosts[0].host=pingpong.example.com' \
  --set 'ingress.hosts[0].paths[0].path=/' \
  --set 'ingress.hosts[0].paths[0].pathType=Prefix'
```

For Minikube ingress, enable the local ingress addon and map the chosen host to the Minikube IP before installing ingress-enabled values.

## HPA

Enable autoscaling without editing templates:

```bash
helm template pingpong charts/pingpong \
  --namespace pingpong-dev \
  --set autoscaling.enabled=true \
  --set autoscaling.minReplicas=2 \
  --set autoscaling.maxReplicas=5 \
  --set autoscaling.targetCPUUtilizationPercentage=65
```

When autoscaling is enabled, the Deployment omits fixed `replicas` and the HPA controls scale.

## Uninstall And Reinstall

Uninstall only removes resources owned by the release in the selected namespace:

```bash
helm uninstall pingpong --namespace pingpong-local
```

The namespace is not deleted by that command. Reinstall with the same release name:

```bash
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-local \
  --create-namespace \
  -f charts/pingpong/values-minikube.yaml
```

Delete the namespace only when it is dedicated to this local test:

```bash
kubectl delete namespace pingpong-local
```

## Troubleshooting

- If Minikube is not running, start it with `minikube start`.
- If pods cannot pull the image, build inside Minikube's Docker environment and use `image.pullPolicy=IfNotPresent`.
- If rollout times out, inspect `kubectl describe pod --namespace <namespace>` and `kubectl logs --namespace <namespace>`.
- If NodePort access is blocked by the local environment, use the port-forward fallback.
- If ingress returns no response, verify the ingress controller, host mapping, and ingress class.
