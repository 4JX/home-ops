---
title: The ArtifactGenerator pattern
created: 2026-12-02
tags: [flux, gitops]
aliases: [notes/artifact-generator-pattern]
---

The original base of this repository is from somewhere in July, when I originally copied [cluster-template](https://github.com/onedr0p/cluster-template) from [onedr0p](https://github.com/onedr0p) to start exploring how to make my own.

## The problem

When [Flux](../docs/fluxcd.md) picks up a new commit, the `flux-system` [GitRepository](https://fluxcd.io/flux/components/source/gitrepositories/) gets a new revision. The Kustomization of the same name starts reconciling, as does every other Kustomization pointing at that GitRepository, even if the outcome is just to decide nothing has changed.

```yaml
path: ./kubernetes/apps/kube-system/cilium/app
sourceRef:
  kind: GitRepository
  name: flux-system
  namespace: flux-system
```

[`path`](https://fluxcd.io/flux/components/kustomize/kustomizations/#path) indicates where to start building once you're reconciling. It's the revision of whatever you put in `sourceRef` that changed, and as far as Git is concerned I've just changed the repository.

## ArtifactGenerator

[`ArtifactGenerator`](https://fluxcd.io/flux/components/source/artifactgenerators/) was introduced in [Flux 2.7](https://fluxcd.io/blog/2025/09/flux-v2.7.0/). It lets you take bits and pieces from one or more sources and put them together into new artifacts.

On 21 November, onedr0p used it to give each app its own artifact in [his home-ops repo](https://github.com/onedr0p/home-ops/commit/2abd126028445e44643926fcddf7992254e233c4). He did the same in [cluster-template](https://github.com/onedr0p/cluster-template/commit/6c14b35d5c63473bfbf1e66789a1405d06661387) on the 29th.

## Shamelessly copying it

With [`source-watcher` enabled](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/flux-system/flux-operator/instance/helmrelease.yaml#L31), my [generator](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/flux-system/artifactgenerator.yaml) matches `kubernetes/apps/{namespace}/{app}` and copies each app's directory into its own `ExternalArtifact`, keeping the directory structure intact.

Bumping the Envoy Gateway chart version now changes the revision of the `envoy-gateway` artifact, while Cilium's stays the same.

```mermaid
flowchart TD
    git["GitRepository · flux-system"] --> root["Root Kustomization"]
    git --> gen["ArtifactGenerator · apps"]
    gen -->|new revision| envoy["ExternalArtifact · envoy-gateway"]
    gen -->|unchanged| cil["ExternalArtifact · cilium"]
    envoy --> app["Kustomization · envoy-gateway"]
    envoy --> config["Kustomization · envoy-gateway-config"]
```

```yaml
path: ./kubernetes/apps/network/envoy-gateway/app
sourceRef:
  kind: ExternalArtifact
  name: envoy-gateway
```

The `ArtifactGenerator` also copies all of [`kubernetes/components`](https://github.com/4JX/home-ops/tree/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/components) into every artifact. That way [app Kustomizations like Authelia](https://github.com/4JX/home-ops/blob/160c69b960249a7cc275b730387fb657fbc1ae9c/kubernetes/apps/security/authelia/database/kustomization.yaml#L4-L6) can still find PostgreSQL and Valkey at the same relative paths.
