# Data Model: Pingpong Helm Chart

## Pingpong Chart

Represents the Helm package at `charts/pingpong`.

**Fields**

- `name`: Must be `pingpong`.
- `path`: Must be `charts/pingpong`.
- `version`: Chart semantic version.
- `appVersion`: Application version reference.
- `templates`: Deployment, Service, Ingress, ConfigMap, Secret, ServiceAccount, HPA, and helpers.

**Validation Rules**

- Chart name and path must not drift from `pingpong` and `charts/pingpong`.
- Chart version must use semantic version syntax.
- Templates must render namespace-scoped resources by default.

## Deployment Values

Represents operator-configurable deployment settings.

**Fields**

- `image.repository`
- `image.tag`
- `image.pullPolicy`
- `replicaCount`
- `service.type`
- `service.port`
- `service.nodePort`
- `ingress.enabled`
- `ingress.hosts`
- `env`
- `secret.env`
- `resources.requests`
- `resources.limits`
- `probes.readiness`
- `probes.liveness`
- `autoscaling`

**Validation Rules**

- Image repository and tag must be non-empty for install.
- Service port and optional NodePort must be valid Kubernetes ports.
- Environment values committed to defaults must be non-secret.
- Resource quantities must be valid Kubernetes quantities.
- Probe paths must be non-empty when probes are enabled.
- HPA max replicas must be greater than or equal to min replicas.

## Local Minikube Values

Represents the local testing values file.

**Fields**

- `image.repository`: Local image name.
- `image.tag`: Local image tag.
- `service.type`: Expected to support NodePort.
- `service.port`: Local service port.
- `env`: Non-secret local runtime values.
- `resources`: Lightweight local sizing.

**Validation Rules**

- Must not contain real secret values.
- Must support local image use without requiring a remote registry.
- Must render a reachable local service configuration.

## Release

Represents one installed chart release in one namespace.

**Fields**

- `releaseName`
- `namespace`
- `resourceNames`
- `labels`
- `selectors`

**Validation Rules**

- Resource names must include release-safe naming unless explicitly overridden.
- Selectors must match pod labels.
- Uninstall must remove release-owned resources without deleting unrelated resources.

## Access Configuration

Represents how users reach the deployed application.

**Fields**

- `nodePortEnabled`
- `nodePort`
- `ingressEnabled`
- `ingressHost`
- `ingressPath`
- `portForwardCommand`
- `accessUrl`

**Validation Rules**

- NodePort and ingress must be independently configurable.
- Ingress disabled mode must render no ingress resource.
- Minikube workflow must print a usable access URL or explicit fallback command.
