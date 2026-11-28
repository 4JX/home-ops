# Open configuration decisions

- **Backups and restores:** choose how to back up application config volumes and
  the k3s datastore, and test a restore. Local volumes and `Retain` policies do
  not provide backups.
- **Gateway TLS:** the shared Gateway only listens on HTTP port 80. Choose
  certificate management and HTTPS routing before sending credentials through it.
- **Application secrets:** SOPS+age is configured through Flux. Set the cluster
  recipient in `.sops.yaml` and supply its private key through bootstrap before
  reconciling encrypted Secrets. Decide whether any workload needs a separate
  secrets backend when adding that workload.
- **Network isolation:** no workload NetworkPolicies are declared. Decide which
  applications need restricted ingress or egress and which connections they need.
- **Observability:** k3s' bundled Metrics Server provides resource metrics. Choose
  monitoring, alerting, and log storage according to the workloads being added.

Component READMEs describe the active configuration and link to its upstream
documentation.
