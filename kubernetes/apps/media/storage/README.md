# Static media storage

The `media` PersistentVolume exposes `/containers/mediaserver` on node `luna`.
It is reserved for the `media` PVC in the `media` namespace; applications in that
namespace can mount the claim. A PVC cannot be referenced directly by a pod in
another namespace.

Mount the whole claim when an application needs hardlinks between `media/`,
`scripts/`, and `torrents/`. Separate volume mounts can prevent hardlinks even
when their backing directories are on the same disk.

The `1Ti` capacity is used for PV/PVC matching; it does not limit usage of the
16 TB filesystem. Node affinity keeps consuming pods on `luna`.

Flux pruning is disabled for both the PV and PVC. Removing their manifests from
Git leaves the resources in the cluster. `Retain` also preserves the PV and data
if the claim is manually deleted; rebinding requires manual handling.

## Documentation

- [Local volumes and node affinity](https://kubernetes.io/docs/concepts/storage/volumes/#local)
- [PV/PVC binding and reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [Flux pruning](https://fluxcd.io/flux/components/kustomize/kustomizations/#prune)
