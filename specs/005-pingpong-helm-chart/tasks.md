# Tasks: Pingpong Helm Chart

**Input**: Design documents from `/specs/005-pingpong-helm-chart/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/helm-values.md](./contracts/helm-values.md), [contracts/minikube-script.md](./contracts/minikube-script.md), [quickstart.md](./quickstart.md)

**Tests**: Automated test files are not required by the prompt, but each user story includes render, lint, shell, Minikube, or uninstall validation tasks because this feature is deployment packaging.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3, US4)
- Include exact file paths in descriptions

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create the required chart/script workspace and root container build entry point.

- [X] T001 Create required Helm chart directory structure in charts/pingpong/templates/
- [X] T002 Create chart metadata with name pingpong, application type, semantic version, and appVersion in charts/pingpong/Chart.yaml
- [X] T003 [P] Create root Dockerfile following the existing apps/web/Dockerfile build/runtime pattern in Dockerfile
- [X] T004 [P] Verify and extend Docker build ignores for node_modules, build outputs, env files, secrets, specs, and tooling metadata in .dockerignore
- [X] T005 [P] Create executable Minikube workflow script shell with strict mode and default variables in scripts/minikube-test.sh

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Define the shared values contract and helper templates required by all chart resources.

**CRITICAL**: No user story work can begin until this phase is complete.

- [X] T006 Create base values matching the public values contract in charts/pingpong/values.yaml
- [X] T007 Create non-secret development overrides in charts/pingpong/values-dev.yaml
- [X] T008 Create non-secret Minikube overrides with local image and NodePort defaults in charts/pingpong/values-minikube.yaml
- [X] T009 Create release-safe name, fullname, chart, labels, selectorLabels, serviceAccountName, and secretName helpers in charts/pingpong/templates/_helpers.tpl
- [X] T010 [P] Add Helm schema validation for image, service ports, nodePort, probes, replicaCount, resources, and HPA values in charts/pingpong/values.schema.json
- [X] T011 Validate values file shape against specs/005-pingpong-helm-chart/contracts/helm-values.md

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel.

---

## Phase 3: User Story 1 - Install Pingpong With Namespace-Safe Defaults (Priority: P1) MVP

**Goal**: Operators can install the `pingpong` chart from `charts/pingpong` into a namespace with safe release names, default service/configuration/resources, and health probes.

**Independent Test**: Run `helm lint charts/pingpong` and `helm template pingpong charts/pingpong --namespace pingpong-dev`; verify Deployment, Service, ConfigMap, Secret, ServiceAccount, release-safe names, labels/selectors, default resources, and health probes render correctly.

### Implementation for User Story 1

- [X] T012 [P] [US1] Implement namespace-safe ServiceAccount template in charts/pingpong/templates/serviceaccount.yaml
- [X] T013 [P] [US1] Implement ConfigMap template with env value rendering and empty-map handling in charts/pingpong/templates/configmap.yaml
- [X] T014 [P] [US1] Implement Secret template with placeholder/operator-supplied values and existingSecret support in charts/pingpong/templates/secret.yaml
- [X] T015 [US1] Implement Deployment template with image, imagePullSecrets, envFrom, serviceAccountName, pod annotations, security contexts, resources, probes, scheduling, labels, selectors, and replicaCount behavior in charts/pingpong/templates/deployment.yaml
- [X] T016 [US1] Implement Service template with configurable type, service.port, targetPort, and optional nodePort in charts/pingpong/templates/service.yaml
- [X] T017 [US1] Add chart install/render documentation for default namespace-safe deployment in charts/pingpong/README.md
- [X] T018 [US1] Run `helm lint charts/pingpong` and fix chart errors in charts/pingpong/
- [X] T019 [US1] Render default release and verify no namespace is hard-coded in charts/pingpong rendered output
- [X] T020 [US1] Render two releases with different names and verify release-owned names/selectors do not collide using charts/pingpong/templates/_helpers.tpl

**Checkpoint**: User Story 1 is independently functional and provides the MVP chart installation path.

---

## Phase 4: User Story 2 - Configure Deployment Values (Priority: P2)

**Goal**: Operators can configure image repository/tag, service port, environment variables, resources, replica count, health probes, and optional HPA without editing templates.

**Independent Test**: Render with custom values and `values-dev.yaml`; verify all supplied settings appear in Deployment, Service, ConfigMap, Secret references, probes, resources, replica/HPA behavior, and values validation rejects invalid ports.

### Implementation for User Story 2

- [X] T021 [P] [US2] Add configurable image, service, env, secret, resources, replicaCount, probes, autoscaling, and scheduling defaults in charts/pingpong/values.yaml
- [X] T022 [P] [US2] Add development image, service port, non-secret env, reduced resources, and disabled ingress overrides in charts/pingpong/values-dev.yaml
- [X] T023 [P] [US2] Implement optional HPA template with autoscaling/v2 CPU target and min/max replicas in charts/pingpong/templates/hpa.yaml
- [X] T024 [US2] Ensure Deployment omits fixed replicas when autoscaling.enabled is true in charts/pingpong/templates/deployment.yaml
- [X] T025 [US2] Ensure probes support configurable enable flags, paths, initial delays, periods, timeouts, and failure thresholds in charts/pingpong/templates/deployment.yaml
- [X] T026 [US2] Document value overrides and validation rules in charts/pingpong/README.md
- [X] T027 [US2] Render `helm template pingpong charts/pingpong --namespace pingpong-dev -f charts/pingpong/values-dev.yaml` and verify dev overrides in charts/pingpong rendered output
- [X] T028 [US2] Render HPA-enabled values and verify HPA renders while Deployment fixed replicas are omitted in charts/pingpong rendered output
- [X] T029 [US2] Render invalid service.port and verify values schema rejects it in charts/pingpong/values.schema.json

**Checkpoint**: User Stories 1 and 2 work independently with default and override-driven deployments.

---

## Phase 5: User Story 3 - Test Locally With Minikube Access Options (Priority: P3)

**Goal**: Developers can deploy with Minikube values, use NodePort access, render optional ingress, and run a helper script that builds the image, installs the chart, waits for rollout, and prints the access URL.

**Independent Test**: Run `bash -n scripts/minikube-test.sh`, render `values-minikube.yaml`, render ingress disabled/enabled cases, and run the script against Minikube when available.

### Implementation for User Story 3

- [X] T030 [P] [US3] Add Minikube image, pull policy, NodePort service, non-secret env, local resources, and probe defaults in charts/pingpong/values-minikube.yaml
- [X] T031 [P] [US3] Implement conditional Ingress template with enabled toggle, className, annotations, hosts, paths, TLS, and service backend in charts/pingpong/templates/ingress.yaml
- [X] T032 [US3] Implement prerequisite checks, Minikube status validation, Minikube Docker environment setup, Docker build, Helm upgrade/install, rollout wait, access URL printing, port-forward fallback, and uninstall output in scripts/minikube-test.sh
- [X] T033 [US3] Make scripts/minikube-test.sh executable and document configurable environment variables in scripts/minikube-test.sh
- [X] T034 [US3] Add Minikube test, NodePort, port-forward, ingress toggle, and troubleshooting docs in charts/pingpong/README.md
- [X] T035 [US3] Run `bash -n scripts/minikube-test.sh` and fix shell syntax in scripts/minikube-test.sh
- [X] T036 [US3] Render `helm template pingpong charts/pingpong --namespace pingpong-local -f charts/pingpong/values-minikube.yaml` and verify NodePort/local image settings in charts/pingpong rendered output
- [X] T037 [US3] Render ingress-disabled defaults and verify no Ingress resource appears from charts/pingpong/templates/ingress.yaml
- [X] T038 [US3] Render ingress-enabled overrides and verify host/path/TLS backend points to the configured Service in charts/pingpong/templates/ingress.yaml
- [X] T039 [US3] Run scripts/minikube-test.sh against Minikube when available and record any skipped-cluster validation note in specs/005-pingpong-helm-chart/quickstart.md

**Checkpoint**: User Stories 1, 2, and 3 work independently for default, custom, and local Minikube workflows.

---

## Phase 6: User Story 4 - Uninstall Cleanly (Priority: P4)

**Goal**: Operators have clear uninstall and reinstall instructions that remove release-owned resources without deleting unrelated namespace resources.

**Independent Test**: Install the chart, follow uninstall instructions, then reinstall with the same release name successfully.

### Implementation for User Story 4

- [X] T040 [US4] Add uninstall, reinstall, and cleanup boundary instructions in charts/pingpong/README.md
- [X] T041 [US4] Add uninstall and reinstall commands to specs/005-pingpong-helm-chart/quickstart.md
- [X] T042 [US4] Verify rendered resources are Helm release-owned and namespace-scoped in charts/pingpong rendered output
- [X] T043 [US4] Validate uninstall/reinstall workflow against Minikube when available and record any skipped-cluster validation note in specs/005-pingpong-helm-chart/quickstart.md

**Checkpoint**: All user stories are independently functional.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Final validation, documentation alignment, and safety checks across the chart and script.

- [X] T044 [P] Update render, install, Minikube, NodePort, port-forward, ingress, HPA, values, and secret-handling documentation in charts/pingpong/README.md
- [X] T045 [P] Update final validation commands and any local environment caveats in specs/005-pingpong-helm-chart/quickstart.md
- [X] T046 Run all quickstart static commands for charts/pingpong and scripts/minikube-test.sh
- [X] T047 Validate rendered manifests with kubeconform-compatible schema checks when available and record any tool gap in specs/005-pingpong-helm-chart/quickstart.md
- [X] T048 Confirm requested chart file inventory exists under charts/pingpong/
- [X] T049 Confirm root Dockerfile exists and .dockerignore covers build, env, secret, repository, and generated-output exclusions
- [X] T050 Scan charts/pingpong, Dockerfile, scripts/minikube-test.sh, and specs/005-pingpong-helm-chart for real secret values

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately.
- **Foundational (Phase 2)**: Depends on Setup completion - blocks all user stories.
- **User Story 1 (Phase 3)**: Depends on Foundational completion and is the MVP path.
- **User Story 2 (Phase 4)**: Depends on Foundational completion and shares Deployment/values surfaces with US1.
- **User Story 3 (Phase 5)**: Depends on Foundational completion and Service/Deployment conventions from US1.
- **User Story 4 (Phase 6)**: Depends on installable resources from US1 and local workflow from US3 for full validation.
- **Polish (Phase 7)**: Depends on all desired user stories being complete.

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational; no dependency on other stories.
- **User Story 2 (P2)**: Can start after Foundational; final checks depend on Deployment/Service from US1.
- **User Story 3 (P3)**: Can start after Foundational; final local access checks depend on Service from US1.
- **User Story 4 (P4)**: Can start after US1; full reinstall validation benefits from US3.

### Within Each User Story

- Values before templates that consume them.
- Templates before render validation.
- Script implementation before script syntax and Minikube validation.
- Documentation before final quickstart validation.
- Secret scan before considering the feature complete.

### Parallel Opportunities

- T003, T004, and T005 can run in parallel after T001/T002 are understood.
- T010 can run in parallel with helper work once values structure is established.
- T012, T013, and T014 can be implemented in parallel before Deployment integration.
- T021, T022, and T023 can run in parallel in US2.
- T030 and T031 can run in parallel in US3.
- T044 and T045 can run in parallel during polish.

---

## Parallel Example: User Story 1

```bash
Task: "T012 [P] [US1] Implement namespace-safe ServiceAccount template in charts/pingpong/templates/serviceaccount.yaml"
Task: "T013 [P] [US1] Implement ConfigMap template with env value rendering and empty-map handling in charts/pingpong/templates/configmap.yaml"
Task: "T014 [P] [US1] Implement Secret template with placeholder/operator-supplied values and existingSecret support in charts/pingpong/templates/secret.yaml"
```

## Parallel Example: User Story 2

```bash
Task: "T021 [P] [US2] Add configurable image, service, env, secret, resources, replicaCount, probes, autoscaling, and scheduling defaults in charts/pingpong/values.yaml"
Task: "T022 [P] [US2] Add development image, service port, non-secret env, reduced resources, and disabled ingress overrides in charts/pingpong/values-dev.yaml"
Task: "T023 [P] [US2] Implement optional HPA template with autoscaling/v2 CPU target and min/max replicas in charts/pingpong/templates/hpa.yaml"
```

## Parallel Example: User Story 3

```bash
Task: "T030 [P] [US3] Add Minikube image, pull policy, NodePort service, non-secret env, local resources, and probe defaults in charts/pingpong/values-minikube.yaml"
Task: "T031 [P] [US3] Implement conditional Ingress template with enabled toggle, className, annotations, hosts, paths, TLS, and service backend in charts/pingpong/templates/ingress.yaml"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup.
2. Complete Phase 2: Foundational.
3. Complete Phase 3: User Story 1.
4. Stop and validate with `helm lint charts/pingpong` and `helm template pingpong charts/pingpong --namespace pingpong-dev`.
5. Demonstrate namespace-safe release rendering.

### Incremental Delivery

1. Add US1 for a valid installable chart.
2. Add US2 for configurable deployment values and HPA.
3. Add US3 for Minikube local testing and access output.
4. Add US4 for uninstall/reinstall confidence.
5. Complete polish and final validation evidence.

### Parallel Team Strategy

With multiple implementers, complete Setup and Foundational first. Then split template work by file, script work, and documentation/validation work while coordinating any tasks that modify `values.yaml`, `deployment.yaml`, or `README.md`.

## Notes

- [P] tasks touch different files or are otherwise independent after their phase prerequisites.
- Every story has an independent render or workflow validation criterion.
- Do not delete or rename existing `charts/my-project` work during this feature.
- Do not commit real secret values anywhere in chart values, templates, scripts, or docs.
