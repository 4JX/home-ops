<!-- markdownlint-disable MD033 -->

# Media storage

**Reference** · [Kubernetes storage](https://kubernetes.io/docs/concepts/storage/)<br>
**API reference** · [PersistentVolume](https://kubespec.dev/kubernetes/v1/PersistentVolume) · [PersistentVolumeClaim](https://kubespec.dev/kubernetes/v1/PersistentVolumeClaim)

Shared storage for media workloads.

## Volume layout

The [volume and claim](app/) provide access to the media filesystem on its host.

**Reference** · [Local volumes](https://kubernetes.io/docs/concepts/storage/volumes/#local) · [Volume binding](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#binding)

## Data retention

The shared volume and claim survive removal from Git, and data is retained after
claim deletion. Rebinding a released volume is manual.

**Reference** · [Volume reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reclaiming) · [Flux pruning](https://fluxcd.io/flux/components/kustomize/kustomizations/#prune)
