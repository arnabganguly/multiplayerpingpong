# Implementation Plan: Pingpong Helm Chart

**Branch**: `005-pingpong-helm-chart` | **Date**: 2026-07-01 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/005-pingpong-helm-chart/spec.md`

## Summary

Create a Helm chart named `pingpong` under `charts/pingpong` for Kubernetes deployment and local Minikube testing. The chart will expose values for image repository/tag, service port, NodePort, ingress, environment variables, resources, replica count, health probes, namespace-safe naming, HPA configuration, and uninstall documentation. Add a root `Dockerfile` if missing and add `scripts/minikube-test.sh` to build the Pingpong image locally, install the chart into Minikube, wait for rollout, and print the access URL.

## Technical Context

**Language/Version**: Helm 3 YAML templates and Bash script; existing application remains TypeScript/Node.js 20 in an npm workspace monorepo.

**Primary Dependencies**: Helm 3, Kubernetes `apps/v1`, `v1`, `networking.k8s.io/v1`, `autoscaling/v2`, Docker, Minikube, kubectl, existing npm build scripts, and existing Docker patterns from `apps/web/Dockerfile`.

**Storage**: N/A for chart and script. Runtime configuration is represented through ConfigMap and Secret placeholder resources.

**Testing**: `helm lint`, `helm template`, rendered manifest inspection/schema validation, `bash -n scripts/minikube-test.sh`, Docker build, Minikube install/upgrade smoke test, rollout wait, access URL check, uninstall/reinstall verification, and secret scan.

**Target Platform**: Kubernetes clusters for chart rendering/deployment; local Minikube as the required developer validation target.

**Project Type**: Infrastructure packaging and local deployment automation for an existing web application repository.

**Performance Goals**: Default chart render completes in under 5 seconds locally; Minikube build/install/rollout completes within 10 minutes after prerequisites are available; access URL is printed within 2 minutes after rollout completes.

**Constraints**: Chart must be named `pingpong` and live at `charts/pingpong`. Required files are `Chart.yaml`, `values.yaml`, `values-minikube.yaml`, `values-dev.yaml`, `templates/deployment.yaml`, `service.yaml`, `ingress.yaml`, `configmap.yaml`, `secret.yaml`, `serviceaccount.yaml`, `hpa.yaml`, and `_helpers.tpl`. Add root `Dockerfile` if missing. Add `scripts/minikube-test.sh`. Local defaults must contain no real secrets. Preserve unrelated existing uncommitted changes, including prior `charts/my-project` work.

**Scale/Scope**: One chart for the primary Pingpong application workload. HPA template is included and configurable, but replica count remains the required default scale control when HPA is disabled.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Code Quality**: PASS - Plan uses conventional chart layout, centralized helper templates, a scoped root Dockerfile, and one local automation script without refactoring unrelated app code.
- **Testing Standards**: PASS - Plan requires chart lint/render, shell syntax checks, Docker build validation, Minikube install/rollout/access validation, uninstall/reinstall validation, and secret scanning.
- **User Experience Consistency**: PASS - No product UI changes. Developer/operator UX is covered by clear values, access output, Minikube workflow, and uninstall instructions.
- **Performance Requirements**: PASS - Render, local deployment, and access-output timing budgets are explicit and verifiable.

## Project Structure

### Documentation (this feature)

```text
specs/005-pingpong-helm-chart/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── helm-values.md
│   └── minikube-script.md
└── tasks.md
```

### Source Code (repository root)

```text
Dockerfile
.dockerignore
charts/
└── pingpong/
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
scripts/
└── minikube-test.sh
```

**Structure Decision**: Create the requested `charts/pingpong` chart as the authoritative chart for this feature. Do not rename or delete prior `charts/my-project` work unless a later task explicitly requests cleanup.

## Complexity Tracking

No constitution violations identified.

## Phase 0 Research Summary

Research decisions are captured in [research.md](./research.md). All planning unknowns are resolved.

## Phase 1 Design Summary

Design artifacts are captured in:

- [data-model.md](./data-model.md)
- [contracts/helm-values.md](./contracts/helm-values.md)
- [contracts/minikube-script.md](./contracts/minikube-script.md)
- [quickstart.md](./quickstart.md)

## Implementation Approach

1. Create `charts/pingpong` with required chart metadata, values files, and templates.
2. Use `_helpers.tpl` for namespace-safe release names, selector labels, service account naming, and secret naming.
3. Implement Deployment, Service, ConfigMap, Secret, ServiceAccount, Ingress, and HPA templates driven entirely by chart values.
4. Add `values.yaml` for safe defaults, `values-dev.yaml` for non-secret development overrides, and `values-minikube.yaml` for local image/NodePort/Minikube defaults.
5. Add a root `Dockerfile` if missing, following the existing `apps/web/Dockerfile` build/runtime pattern unless implementation discovers a better repo-local convention.
6. Verify `.dockerignore` includes Node, build output, environment, secret, test-output, repository metadata, and Spec Kit artifacts needed for efficient safe builds.
7. Add `scripts/minikube-test.sh` to validate prerequisites, build the local image for Minikube, install/upgrade the chart, wait for rollout, and print access/uninstall instructions.
8. Document install, Minikube test, access via NodePort or port-forward, ingress toggle, values overrides, and uninstall/reinstall.

## Validation Plan

- Run `helm lint charts/pingpong`.
- Run `helm template pingpong charts/pingpong --namespace pingpong-dev`.
- Run `helm template pingpong charts/pingpong --namespace pingpong-dev -f charts/pingpong/values-dev.yaml`.
- Run `helm template pingpong charts/pingpong --namespace pingpong-local -f charts/pingpong/values-minikube.yaml`.
- Run ingress-enabled and HPA-enabled render checks.
- Run `bash -n scripts/minikube-test.sh`.
- Run `scripts/minikube-test.sh` against Minikube when available.
- Verify rollout success and printed access URL.
- Run uninstall and reinstall with the same release name.
- Scan chart values, templates, Dockerfile, and script for real secret values.

## Post-Design Constitution Check

- **Code Quality**: PASS - Design keeps changes scoped to deployment packaging, centralizes naming logic, and avoids disturbing unrelated features.
- **Testing Standards**: PASS - Static, render, local script, Minikube, access, uninstall, and secret-scan checks are defined.
- **User Experience Consistency**: PASS - Operator/developer workflow is documented with clear install, access, local test, and uninstall commands.
- **Performance Requirements**: PASS - Render and local deployment budgets remain measurable in validation.
