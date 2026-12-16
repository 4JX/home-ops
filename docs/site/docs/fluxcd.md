---
title: FluxCD
tags: [flux, gitops]
---

## Flux

[Flux](https://fluxcd.io/flux/) is a set of GitOps controllers for Kubernetes. The controllers periodically compare the cluster's current state with the desired state defined in a source such as a Git repository and apply changes to bring them into sync.

## Flux Operator

[Flux Operator](https://fluxoperator.dev/docs/) installs and manages the Flux controllers. A `FluxInstance` defines which controllers to run and which source to sync with the cluster.

In this cluster, the `GitRepository` tracks `main` and the root `Kustomization` applies the manifests under `kubernetes/apps`. An [`ArtifactGenerator`](../lab-notes/20261202-artifact-generator.md) creates a separate source artifact for each app, including its manifests and the shared components.

## Dependencies

[Flux RFC #5879](https://github.com/fluxcd/flux2/issues/5879) proposes adding `apiVersion` and `kind` to `spec.dependsOn`. This would let an application's `Kustomization` depend directly on a CloudNativePG `Cluster`, for example.
