# OpenEBS

**Project** · [Docs](https://openebs.io/docs/) · [GitHub](https://github.com/openebs/openebs) · [ZFS LocalPV](https://github.com/openebs/zfs-localpv)

OpenEBS provisions local ZFS datasets on Luna's [`k8s` pool](../../../../nix/hosts/luna/disko.nix) via [ZFS LocalPV](app/helmrelease.yaml).

## Storage classes

| [StorageClass](app/storageclass.yaml) | Use | ZFS record size |
| --- | --- | --- |
| `openebs-zfs` | Cluster default | 128 KiB |
| `openebs-zfs-postgres` | [CloudNativePG databases](../../../components/cnpg/) | 8 KiB |

> [!NOTE]
> Pods using these volumes must run on `luna`.

**Reference** · [ZFS StorageClass parameters](https://openebs.io/docs/user-guides/local-storage-user-guide/local-pv-zfs/configuration/zfs-storageclass-parameters) · [Volume binding](https://kubernetes.io/docs/concepts/storage/storage-classes/#volume-binding-mode) · [Reclaim policy](https://kubernetes.io/docs/concepts/storage/storage-classes/#reclaim-policy)
