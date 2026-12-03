# Reloader

**Project** · [Docs](https://docs.stakater.com/reloader/latest/) · [GitHub](https://github.com/stakater/Reloader)

Reloader rolls workloads when their referenced Secrets or ConfigMaps change,
so applications that read configuration at startup pick up updates without
manual restarts. Workload annotations control which changes trigger a rollout.

The annotation-based strategy keeps restart bookkeeping out of application
environment variables.

**Reference** · [Annotations](https://docs.stakater.com/reloader/latest/reference/annotations.html) · [Helm values](https://docs.stakater.com/reloader/latest/reference/helm-values.html) · [Flux integration](https://docs.stakater.com/reloader/latest/how-to-guides/use-reloader-with-flux.html)
