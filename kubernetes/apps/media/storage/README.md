# Media storage

**Reference** · [Kubernetes storage](https://kubernetes.io/docs/concepts/storage/)<br>
**API reference** · [PersistentVolume](https://kubespec.dev/kubernetes/v1/PersistentVolume) · [PersistentVolumeClaim](https://kubespec.dev/kubernetes/v1/PersistentVolumeClaim)

Shared HDD storage for media workloads, separate from the SSD-backed
[application config storage](../../kube-system/local-path-provisioner/).
Applications use a common filesystem for downloads and media libraries so files
can be hardlinked between them.

## Volume layout

The [volume and claim](app/) provide access to the media filesystem on its host.
Applications needing hardlinks use a common volume mount; separate mounts can
prevent hardlinks even when backed by the same disk.

**Reference** · [Local volumes](https://kubernetes.io/docs/concepts/storage/volumes/#local) · [Volume binding](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#binding)

## Data retention

The shared volume and claim survive removal from Git, and data is retained after
claim deletion. Storage cleanup is kept separate from application removal;
rebinding a released volume requires manual handling.

**Reference** · [Volume reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reclaiming) · [Flux pruning](https://fluxcd.io/flux/components/kustomize/kustomizations/#prune)
