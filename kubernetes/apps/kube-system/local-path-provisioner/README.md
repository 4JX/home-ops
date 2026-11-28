# Local-path provisioner

A PVC without a `storageClassName` uses the default `local-path` StorageClass.
The provisioner creates its directory under `/containers/config/kubernetes`
on the SSD. `defaultVolumeType: local` makes the resulting PV a local volume
with node affinity, so a pod using it must run on the node holding that data.

`reclaimPolicy: Retain` leaves the PV and data behind when its PVC is deleted.
Reusing or deleting that retained volume requires manual handling. PVCs provide
an application-facing storage reference; this provisioner still stores ordinary
host directories and does not provide native volume snapshots or replication.

Bulk media uses the separate [static HDD volume](../../media/storage/).

## Documentation

- [Local-path provisioner configuration](https://github.com/rancher/local-path-provisioner#configuration)
- [Chart values](https://github.com/rancher/local-path-provisioner/blob/master/deploy/chart/local-path-provisioner/values.yaml)
- [StorageClasses](https://kubernetes.io/docs/concepts/storage/storage-classes/)
- [Persistent volume reclaiming](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reclaiming)
