# Contract: Pingpong Helm Values

This contract defines the supported values surface for `charts/pingpong`.

## Required Files

```text
charts/pingpong/
├── Chart.yaml
├── values.yaml
├── values-dev.yaml
├── values-minikube.yaml
└── templates/
    ├── _helpers.tpl
    ├── configmap.yaml
    ├── deployment.yaml
    ├── hpa.yaml
    ├── ingress.yaml
    ├── secret.yaml
    ├── service.yaml
    └── serviceaccount.yaml
```

## Values Shape

```yaml
replicaCount: 2

image:
  repository: pingpong
  tag: local
  pullPolicy: IfNotPresent

imagePullSecrets: []
nameOverride: ""
fullnameOverride: ""

serviceAccount:
  create: true
  annotations: {}
  name: ""

podAnnotations: {}
podSecurityContext:
  runAsNonRoot: true
securityContext: {}

containerPort: 8080

service:
  type: ClusterIP
  port: 80
  targetPort: http
  nodePort: null

ingress:
  enabled: false
  className: ""
  annotations: {}
  hosts:
    - host: pingpong.local
      paths:
        - path: /
          pathType: Prefix
  tls: []

env: {}

secret:
  create: true
  existingSecret: ""
  env: {}

resources:
  requests:
    cpu: 50m
    memory: 64Mi
  limits:
    cpu: 250m
    memory: 128Mi

probes:
  readiness:
    enabled: true
    path: /health/ready
    initialDelaySeconds: 5
    periodSeconds: 10
    timeoutSeconds: 2
    failureThreshold: 3
  liveness:
    enabled: true
    path: /health/live
    initialDelaySeconds: 15
    periodSeconds: 20
    timeoutSeconds: 2
    failureThreshold: 3

autoscaling:
  enabled: false
  minReplicas: 2
  maxReplicas: 5
  targetCPUUtilizationPercentage: 65

nodeSelector: {}
tolerations: []
affinity: {}
```

## Behavioral Contract

- `Chart.yaml` name must be `pingpong`.
- Default resources must not hard-code a namespace.
- If `autoscaling.enabled` is false, Deployment uses `replicaCount`.
- If `autoscaling.enabled` is true, HPA renders and Deployment omits fixed replicas.
- If `service.type` is `NodePort` and `service.nodePort` is set, Service renders that nodePort.
- If `ingress.enabled` is false, no Ingress resource is rendered.
- If `secret.existingSecret` is set, Deployment references it and chart-managed secret data is not required.
- `values-dev.yaml` and `values-minikube.yaml` must contain only non-secret defaults.
