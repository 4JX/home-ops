# Reloader

Reloader watches Secrets and ConfigMaps across the cluster and restarts workloads
that opt in. `reloadStrategy: annotations` triggers a rollout by updating the
pod template's annotations rather than injecting reload environment variables.
The chart uses a digest-pinned OCI source managed by Flux.

Add `reloader.stakater.com/auto: "true"` to a Deployment or StatefulSet's metadata
annotations to watch its referenced Secrets and ConfigMaps. For app-template,
place it under `controllers.<controller>.annotations`. Applications that reload
their own configuration do not need to opt in.

Reloader has no Prometheus monitor configured because this cluster does not yet
install the monitoring CRDs.

## Documentation

- [Reloader configuration](https://github.com/stakater/Reloader#how-to-use-reloader)
