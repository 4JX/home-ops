# Local-path provisioner

**Project** · [Docs](https://github.com/rancher/local-path-provisioner#readme) · [GitHub](https://github.com/rancher/local-path-provisioner)

Local-path provisioner provisions host-directory volumes for application
configuration and other persistent state.

**Configuration** · [Provisioner](https://github.com/rancher/local-path-provisioner#configuration) · [Chart values](https://github.com/rancher/local-path-provisioner/blob/master/deploy/chart/local-path-provisioner/values.yaml)

## Host integration

Volumes are bound to the node containing their data. The
[host module](local-path-provisioner.host.nix) creates the backing directory and
requires the config storage mount before k3s starts.

**Reference** · [Local volumes](https://kubernetes.io/docs/concepts/storage/volumes/#local) · [StorageClasses](https://kubernetes.io/docs/concepts/storage/storage-classes/)

## Data retention

Volumes and data are retained after claim deletion.

**Reference** · [Volume reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reclaiming)
