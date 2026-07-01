# Quickstart: Pingpong Helm Chart

## Render Checks

```bash
helm lint charts/pingpong
helm template pingpong charts/pingpong --namespace pingpong-dev
helm template pingpong charts/pingpong --namespace pingpong-dev -f charts/pingpong/values-dev.yaml
helm template pingpong charts/pingpong --namespace pingpong-local -f charts/pingpong/values-minikube.yaml
helm template pingpong charts/pingpong --namespace pingpong-dev --set autoscaling.enabled=true
helm template pingpong charts/pingpong --namespace pingpong-dev --set ingress.enabled=true --set ingress.className=nginx --set 'ingress.hosts[0].host=pingpong.example.com' --set 'ingress.hosts[0].paths[0].path=/' --set 'ingress.hosts[0].paths[0].pathType=Prefix'
```

Invalid values should fail schema validation:

```bash
helm template pingpong charts/pingpong --namespace pingpong-dev --set service.port=0
```

## Minikube Test

```bash
scripts/minikube-test.sh
```

Expected result:

- Local image is built.
- Chart is installed or upgraded in Minikube.
- Rollout completes.
- Recommended port-forward access and best-effort NodePort URL are printed.

## Manual Minikube Install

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

## Port-Forward Fallback

```bash
kubectl port-forward service/pingpong 8080:8080 --namespace pingpong-local
```

Then open `http://localhost:8080`. Use this path if the Minikube NodePort URL does not respond from the host.

## Uninstall

```bash
helm uninstall pingpong --namespace pingpong-local
```

This removes Helm release-owned resources in `pingpong-local`. It does not delete unrelated resources or the namespace.

## Reinstall Check

```bash
helm upgrade --install pingpong charts/pingpong \
  --namespace pingpong-local \
  --create-namespace \
  -f charts/pingpong/values-minikube.yaml
```

## Static Validation

```bash
bash -n scripts/minikube-test.sh
find charts/pingpong -maxdepth 2 -type f -print | sort
```

When `kubeconform` is available, validate rendered manifests:

```bash
helm template pingpong charts/pingpong --namespace pingpong-dev | kubeconform -strict -summary
```

Cluster-dependent validation is skipped when Minikube is unavailable or not running. In that case, use the render checks above and rerun `scripts/minikube-test.sh` after `minikube start`.

Current local validation note: Minikube install, rollout, uninstall, and reinstall completed successfully. Port-forward access returned `200 OK` for `/` and `{"status":"ok"}` for `/health/ready`. The Minikube NodePort URL did not respond from the host in this environment, so `http://localhost:8080` via port-forward is the verified local access path. `kubeconform` was not installed locally, so schema validation was limited to Helm rendering and Helm values schema checks.

## Troubleshooting

- If Minikube is not running, start it and rerun the script.
- If the image cannot be pulled, confirm the image was built for Minikube and pull policy is not forcing a remote pull.
- If rollout fails, inspect pod events and logs in the selected namespace.
- If NodePort is inconvenient, use the port-forward fallback.
- If ingress is enabled locally, ensure the required local ingress support is available.
