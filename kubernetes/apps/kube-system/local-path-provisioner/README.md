# Local-path provisioner

**Project** · [Docs](https://github.com/rancher/local-path-provisioner#readme) · [GitHub](https://github.com/rancher/local-path-provisioner)

Local-path provisioner gives applications persistent storage backed by host
directories. It is used here for application configuration and other persistent
state on the SSD; bulk media has [separate HDD storage](../../media/storage/).

**Configuration** · [Provisioner](https://github.com/rancher/local-path-provisioner#configuration) · [Chart values](https://github.com/rancher/local-path-provisioner/blob/master/deploy/chart/local-path-provisioner/values.yaml)

## Host integration

Storage stays with the host holding the data. The [NixOS module](../../../../README.md#host-configuration)
provides the backing directory and mount requirements, preventing k3s from starting
when the expected storage is unavailable.

**Reference** · [Local volumes](https://kubernetes.io/docs/concepts/storage/volumes/#local) · [StorageClasses](https://kubernetes.io/docs/concepts/storage/storage-classes/)

## Data retention

Volumes are retained after claim deletion, keeping data cleanup separate from
application removal. Reuse or deletion of retained volumes requires deliberate
handling; backups remain a separate concern.

**Reference** · [Volume reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reclaiming)
