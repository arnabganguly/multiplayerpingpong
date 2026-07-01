# Research: Pingpong Helm Chart

## Decision: Create a new authoritative chart at `charts/pingpong`

**Rationale**: The feature explicitly requires chart name `pingpong` and path `charts/pingpong`. Creating this path avoids ambiguity with prior `charts/my-project` work and makes the chart name align with the application.

**Alternatives considered**: Renaming existing `charts/my-project` might be efficient, but it risks destroying or confusing unrelated uncommitted work. Keeping only `charts/my-project` was rejected because it violates the requested chart name and path.

## Decision: Provide three values files

**Rationale**: `values.yaml` should remain safe and general, `values-dev.yaml` should provide non-secret development overrides, and `values-minikube.yaml` should optimize for local image and NodePort testing. This keeps environments understandable without template edits.

**Alternatives considered**: A single values file with command-line overrides would reduce files but make local testing less repeatable. Embedding Minikube settings in default values would make shared deployments too local-specific.

## Decision: Include HPA template but keep replica count as default scale control

**Rationale**: The user explicitly requested `hpa.yaml`, while the spec requires replica count. The cleanest approach is optional HPA rendering controlled by values; when disabled, Deployment uses `replicaCount`.

**Alternatives considered**: Always enabling HPA would not work in clusters without metrics support and would complicate local Minikube testing. Omitting HPA would miss a requested file.

## Decision: Root Dockerfile builds the primary web workload

**Rationale**: The request asks for a root Dockerfile if missing and the spec assumes a primary Pingpong workload. The existing web Dockerfile pattern provides the simplest local deployable application for browser access and health checks.

**Alternatives considered**: A multi-service image was rejected because it would mix web/realtime/simulator concerns and exceed the requested chart scope. Using only app-specific Dockerfiles would make `scripts/minikube-test.sh` less simple from repo root.

## Decision: Minikube script builds inside Minikube Docker and prints NodePort URL

**Rationale**: Building against Minikube's Docker daemon avoids registry setup and makes the image immediately available. Printing the service URL completes the developer feedback loop requested by the feature.

**Alternatives considered**: Pushing to a local registry or using `minikube image load` both work, but they add steps. Port-forward-only access was rejected because NodePort support is explicitly required.
