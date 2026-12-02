# Kubernetes reference repository evolution

Reviewed on 1 December 2026, from the reference clones made on 5 July 2026.

The most useful changes are per-application Flux artifacts, more deliberate
reconciliation and bootstrap boundaries, recoverable application storage,
selective network isolation, and a less Cloudflare-dependent template. This
repository already adopted inline OCI chart sources and controller-level SOPS
decryption. Its immediate priorities remain HTTPS and recoverable data; the newer
Flux structure is a useful next improvement, rather than a prerequisite for
running this small cluster.

This is a research record and adoption backlog. Suggested applications below are
judgments for the current NixOS/k3s configuration, not changes applied to it.

## Comparison boundaries

The local reference repositories are complete Git clones. Their reflogs identify
the clone events, so the baseline is their actual checked-out commit, rather than
the date of the first commit in this repository.

| Repository | Baseline | Reviewed endpoint | Commits in range |
| --- | --- | --- | ---: |
| `onedr0p/home-ops` | [`aa6275110d6a`](https://github.com/onedr0p/home-ops/commit/aa6275110d6a0fb4af6ebbbda617117ba0724899), cloned 5 July at 20:41:43 CEST | [`93b48145b78a`](https://github.com/onedr0p/home-ops/commit/93b48145b78a5c909c19e88587d33077de383f31), 1 December | 1,223 |
| `bjw-s-labs/home-ops` | [`eda59822b7d0`](https://github.com/bjw-s-labs/home-ops/commit/eda59822b7d0926d40e473671882f5e340b3833e), cloned 5 July at 20:42:02 CEST | [`d34fa6434130`](https://github.com/bjw-s-labs/home-ops/commit/d34fa6434130ef3dc844f0f3087230b3f82ebb51), 1 December | 1,576 |
| `onedr0p/cluster-template` | [`fe452d19a2d7`](https://github.com/onedr0p/cluster-template/commit/fe452d19a2d73202e3eeeab25358ee4e3a92aba0), last commit before the first reference clone | [`b1b97be2f61e`](https://github.com/onedr0p/cluster-template/commit/b1b97be2f61e5a16b3dde03d58260e26830bc3a4), 29 November | 348 |

There is no local template clone, so its baseline is an inferred comparison point,
not evidence that this project was generated from that exact template revision.
The endpoints above freeze what “now” means. The bjw-s repository is a GitHub
mirror of its Forgejo repository; the review follows the history available in
that mirror.

The review covered commit subjects across all 3,147 commits, endpoint file and
layout differences, and the introduction and follow-up diffs for the changes
below. Routine image, chart, action, dashboard and tool version increments are
excluded unless they changed configuration or operating procedures. Adoption
dates describe these repositories; they are not claims about when a feature
first became available upstream. Final configurations were checked to distinguish
retained changes from experiments that were subsequently reverted.

The companion [source ledger](2026-12-01-reference-evolution-sources.tsv) contains
full commit IDs, author and committer timestamps, subjects and URLs for the cited
changes. [Comparison metadata](2026-12-01-reference-evolution-ranges.json) records
the exact ranges and local baseline.

## What is most relevant here

| Priority | Change | Current local position | Suggested application |
| --- | --- | --- | --- |
| First | Backups and tested restores | SSD local-path config volumes and an HDD media PV; backup choice remains open | Establish recoverable config and datastore backups before adding important state. Evaluate CSI only if its benefits justify a migration. |
| First | HTTPS with an explicit exposure model | One HTTP-only shared Envoy Gateway | Choose internal-only or public access, certificate issuer and DNS before routing credentials. |
| First | Selective network policies | No workload policies | Start with application-specific ingress and egress as workloads are added. |
| Soon | Flux ArtifactGenerator | Every child reads the whole Git source | Pilot one ordinary app, then migrate sources with a documented Git fallback. |
| Soon | Flux health and patch composition | Operator and Instance do not wait; defaults live in `cluster-apps` | Make dependencies meaningful and preserve app overrides if centralizing more defaults. |
| Soon | Rendered configuration in CI | Flate is packaged and in the dev shell; CI runs Nix checks | Add a full Flux render/validation gate alongside Nix checks. |
| Already adopted | Inline OCI chart sources and common bootstrap inputs | Present in all local HelmReleases and `nix/bootstrap.nix` | Preserve these when borrowing examples that still use separate sources. |
| Conditional | CNPG, Miroir, VictoriaMetrics, registry cache, sandboxed runners | Not installed | Revisit when their workloads or operational needs exist. |
| Talos only | topf, multi-document machine configs, VIP and certificate tasks | Host configuration uses NixOS/k3s | Keep the operational lessons; there is no reason here to migrate the host OS. |

## Flux reconciliation

### Per application artifacts reduce unrelated rebuilds

**Retained in onedr0p and the template; absent from bjw-s at the reviewed endpoint.**
On 21 November, onedr0p enabled `source-watcher` and introduced an
`ArtifactGenerator`. The template followed on 29 November. Instead of making
every application Kustomization read the `flux-system` GitRepository, the generator
discovers `kubernetes/apps/{namespace}/{app}` and builds an `ExternalArtifact` for
each app. The root still reads Git to apply namespaces, the generator and child
Kustomization definitions. Each child then builds from its app artifact.
[Controller enablement][o-watcher], [application conversion][o-artifacts],
[template adoption][t-artifacts].

The key benefit is content-based revisions: unrelated app edits need not trigger
another app's build. `originRevision: "@repo"` retains Git provenance without
making every artifact revision equal to the Git commit. Applications still
reconcile on their configured intervals. [Flux source decomposition](https://fluxcd.io/flux/components/source/artifactgenerators/#source-decomposition-example).

Several details matter when adopting the final pattern:

- Both repos moved artifacts into the application's namespace, with `name:
  "{app}"` and `namespace: "{namespace}"`. This avoids name collisions between
  identically named apps in different namespaces and removes cross-namespace
  `sourceRef` boilerplate. [Onedr0p follow-up][o-artifact-namespaces],
  [template follow-up][t-artifact-namespaces].
- The artifact retains the original directory layout and includes
  `kubernetes/components/**`, so relative component paths still work. Every
  shared component change can consequently invalidate every app artifact;
  this isolates ordinary app changes, not all changes.
- The template marks the component copy `optional: true`, because a fresh
  repository may have no components directory. This repository currently has
  none either.
- Different app artifacts have different revisions. The template explicitly
  accounts for dependencies no longer sharing one Git revision and sets a
  two-minute retry interval. Keep real readiness dependencies and do not assume
  all apps move through one commit in lockstep. [Template integration][t-artifacts].
- Flux itself is a recovery dependency. Both place Instance and Operator under
  one `flux-operator` app directory so they share an artifact, and document
  temporarily pointing their Kustomizations back at the GitRepository if
  source-watcher is broken. Moving the Instance also requires changing bootstrap
  manifest paths. [Onedr0p directory move][o-instance-directory],
  [template integration][t-artifacts].

**For this cluster:** the existing directory shape fits, but an extra controller
may not buy much with the current number of apps. When piloting it, enable the
controller and confirm its CRDs first, publish one artifact, then switch that
app's source. Verify an unrelated edit does not change its artifact revision,
and exercise the Git fallback before making Flux depend on itself this way.

### Direct app synchronization removes a reconciliation layer

Onedr0p switched `FluxInstance.sync.path` from `kubernetes/flux/cluster` to
`kubernetes/apps` on 15 October; the template followed on 23 October. Defaults
previously patched by `cluster-apps` moved into the Operator's customization of
the generated root Kustomization. Bjw-s retains the intermediate root.
[Onedr0p change][o-direct-sync], [template change][t-direct-sync].

This is a simplification, not a requirement for ArtifactGenerator. The migration
has a deletion hazard: onedr0p first set the outgoing `cluster-apps`
`deletionPolicy: Orphan`, then removed its definition. Otherwise deletion can
garbage-collect resources that the new root is about to manage.
[Preparation commit][o-orphan].

**For this cluster:** the old shape is still valid. If simplifying it, preserve
the SOPS patch currently in
[`cluster-apps.yaml`](../../kubernetes/flux/cluster/cluster-apps.yaml), plan the
handoff of its inventory, and update the Instance sync path. Do not remove the
intermediate Kustomization in a single unplanned cleanup.

### Central defaults must preserve application overrides

The template's 2 November fix is more consequential than removing YAML
boilerplate. Its central HelmRelease defaults now prepend a patch to each child
Kustomization's `spec.patches`, allowing the app's later patches to override
defaults. Every child must explicitly have `patches: []` or an existing list;
adding at `/spec/patches/0` fails when the list is absent. One malformed child
can therefore break the root build. [Patch composition fix][t-patch-order].

**For this cluster:** the current central patch only enables SOPS. If importing
the newer template's CRD, retry, cleanup or deletion defaults, import its
composition rules and render the full tree. Onedr0p's and the template's current
patch strategies differ; choose one deliberately instead of combining snippets.

### Dependencies increasingly represent API requirements

Onedr0p removed storage-availability dependencies and bootstrapped Kopiur and
snapshot CRDs separately in August. Applications can be applied while storage is
recovering rather than blocking Git reconciliation on every storage outage.
Bjw-s normalized `wait`, removed redundant metadata/timeouts, and later removed
its Kopiur dependency too. [Storage dependency removal][o-storage-dependencies],
[Kopiur CRDs][o-kopiur-crds], [snapshot CRDs][o-snapshot-crds],
[availability edges][o-availability], [bjw-s normalization][b-wait],
[bjw-s Kopiur dependency][b-kopiur-dependency].

This does not mean removing all `dependsOn`. The template now manages
`prometheus-operator-crds` through Flux after bootstrap rather than leaving its
version only in bootstrap. Database image catalogs and backup plugins still
have explicit prerequisites. Bjw-s checks the Kanidm resource's `Available`
condition, and onedr0p added an explicit CNPG `Ready` check.
[Ongoing CRD management][t-monitoring-crds], [CNPG readiness][o-cnpg-ready],
[Kanidm provisioning and health checks][b-identity-provision].

**For this cluster:** retain the dependency from Gateway resources to the
controller/CRD installation. Consider `wait: true` or a targeted HelmRelease health
check for `flux-operator`, since `flux-instance` depends on it. A dependency on a
Kustomization with no health checks does not prove its Helm install finished;
the existing Kubernetes README already explains this distinction.

### Controller sizing follows workload and disk limits

Bjw-s reduced kustomize-controller concurrency from 20 to 8 on 29 July after
reconciliation bursts caused etcd write contention on a single node with shared
SATA storage. It also enabled periodic etcd compaction. By 29 November, onedr0p
and the template replaced several manual worker/resource/cache patches with
`cluster.size: medium`. Bjw-s retains its manual settings.
[Contention fix and rationale][b-etcd], [onedr0p preset][o-size],
[template preset][t-size].

**For this cluster:** prefer a supported size preset over a copied collection of
worker flags, but choose it for measured workload. There is no reason to copy
`medium` simply because the references use it. Verify the actual k3s datastore
before considering the reference's etcd settings. The Operator defines size as
controller scaling based on application count and deployment frequency.
[FluxInstance sizing](https://fluxoperator.dev/docs/crd/fluxinstance/#cluster-size).

### Inline chart sources are already adopted locally

Onedr0p converted separate `OCIRepository` files and `chartRef` references to
`HelmRelease.spec.chart.kind: OCIRepository` on 27 November; the template followed
on 29 November. Bootstrap now reads those inline chart coordinates too. Bjw-s
still uses separate sources. [Onedr0p conversion][o-inline],
[Renovate follow-up][o-inline-renovate], [template conversion][t-inline].

Inline sources keep chart selection and values in one HelmRelease update. Flux
documents atomic chart/values changes as an advantage; shared source reuse is
the tradeoff. [Helm chart templates](https://fluxcd.io/flux/components/helm/helmreleases/#chart-template).

**For this cluster:** already present, including chart digests, bootstrap reading
the same values and chart digest, and Renovate scanning Kubernetes manifests.
Preserve this newer pattern when taking older examples from the references.
Likewise, the template's controller-level SOPS key and several controller tuning
flags already existed at the July baseline: they are useful context, not new
discoveries in this period.

## Networking and exposure

### DNS hosting and application exposure are separate choices

The template became Git-provider agnostic on 20 July and made Cloudflare
optional through separate DNS and ingress modes. November follow-ups added
direct ingress with any DNS host and a custom ClusterIssuer. The resulting
choices include Cloudflare Tunnel, direct public ingress and internal-only
service; webhooks can be disabled or matched to the Git host's payload format.
[Git providers][t-git-provider], [DNS and ingress modes][t-cloudflare],
[custom issuer][t-custom-issuer], [webhook default fix][t-webhook].

When using the built-in internal CA, the template keeps the CA key stable across
renewals and gives the CA a long lifetime. This avoids silently invalidating the
trust anchor imported by clients. Public Git hosts cannot necessarily reach a
LAN webhook or trust that CA; polling remains a valid choice.
[CA stability fix][t-internal-ca].

**For this cluster:** resolve the open TLS decision without inheriting a
Cloudflare dependency just because it is in an old example. For LAN-only use,
choose internal DNS and either a trusted public certificate or a managed private
CA. Public exposure needs an explicit ingress and authentication decision.
The local repository is public and Flux polls it; deploy keys and webhooks are
optional features, not missing bootstrap requirements.

### Load balancers no longer need to open incidental NodePorts

Onedr0p and the template disabled NodePort allocation for Envoy's LoadBalancer
Services on 18 November. The template did the same for its DNS Service, then
restored NodePorts selectively for non-Cilium load-balancer classes that need
them. [Envoy change][o-no-nodeports], [template Envoy][t-no-nodeports],
[DNS change][t-dns-nodeports], [class-dependent correction][t-nodeports-class].

**For this cluster:** Cilium handles Service forwarding and L2 VIP announcement,
so `EnvoyProxy.spec.provider.kubernetes.envoyService.allocateLoadBalancerNodePorts:
false` is a directly relevant candidate. Inspect the generated Service as well:
Kubernetes does not automatically remove already allocated `nodePort` fields
when this flag changes. Retain NodePorts if a future load balancer actually uses
them. [Kubernetes allocation behavior](https://kubernetes.io/docs/concepts/services-networking/service/#disabling-load-balancer-nodeport-allocation).

### Address pools reserve intended VIPs for intended Services

The November template fixes changed the Cilium pool from a broad node-subnet
allocation to explicit gateway `/32` addresses and a `serviceSelector` limiting
it to gateway/DNS Services. It added explicit announcement modes (`l2`, `bgp`,
`none`) and per-Gateway load-balancer classes. LB IPAM and BGP resources also
moved to `cilium.io/v2`; the L2 policy remains `v2alpha1`.
[Pool and address validation][t-address-pool], [announcement/classes][t-announce],
[API migration][t-cilium-v2].

**For this cluster:** the current pool is already limited to one IP,
`192.168.1.120`, and uses the newer pool API. It does not restrict which Service
can claim that IP. Consider a selector for the actual generated Envoy Service so
an unrelated LoadBalancer cannot consume the sole VIP. Expand the pool only with
addresses reserved outside DHCP and node/router addresses. Keep the existing L2
design unless the network has a concrete need for BGP.

### A public edge can forward traffic without terminating application TLS

Bjw-s replaced its in-cluster Towonel tunnel agent with native WireGuard in
September and moved the public-edge routing arrangement to Icarus. The retained
design uses Caddy layer-4 forwarding on the public server and PROXY protocol v2
on dedicated Envoy listeners. Cilium limits those proxy listeners to the tunnel
peer, while direct listeners remain separate. The HTTPS proxy listener also
removes incoming `x-forwarded-for` before processing application traffic.
[WireGuard conversion][b-wireguard], [Icarus follow-up][b-public-edge].

**For this cluster:** an alternative to Cloudflare Tunnel if public ingress is
needed and inbound connectivity is awkward. It adds a VPS, routing and key
management, so it is premature for the current LAN gateway. The reusable lesson
is the trust boundary: client-address metadata is only meaningful when the proxy
connection itself is restricted to the trusted edge.

### Gateway retries and timeouts need application semantics

Onedr0p adjusted client buffers, upstream/downstream idle timeouts and keepalive
in September, then limited reset retries to `reset-before-request` rather than
retrying a reset after the application may already have processed a request.
The template's final policy includes `connect-failure`, `refused-stream` and
`reset-before-request`. [Timeout changes][o-gateway-timeouts],
[Cloudflared idle alignment][o-gateway-idle], [retry correction][o-gateway-retry].

**For this cluster:** there are no imported traffic policies yet. When adding
them, avoid copying media-server buffer sizes or unlimited request timeouts
globally. Start with the app's upload, streaming, WebSocket and request replay
requirements, then add narrow policies where needed.

### Network isolation became more explicit and application specific

Bjw-s added label-selected egress profiles in August and tightened downloads
ingress and lateral egress in November. The policies name the required
application peers and ports, and distinguish the internal Envoy Gateway as an
ingress source. Internet access and API access are explicit profile choices.
[Profile introduction][b-netpol], [downloads restrictions][b-downloads-netpol].

This is selective restriction, not a universal default-deny design: the current
`allow-default-egress` policy still broadly allows unlabeled workloads.
Copying application policies without the cluster-wide policy context can change
their effect. DNS and monitoring connectivity also need deliberate treatment.

**For this cluster:** establish a policy pattern as the first workloads are added:
Gateway-to-app ingress, app-to-required-peer egress, DNS, and narrowly justified
Internet/API access. Validate both allowed and denied connections. Cilium and
Gateway deployment alone do not provide application isolation.

## Storage and recovery

### Miroir replaced OpenEBS for local and replicated block storage

Both references moved from OpenEBS to Miroir in July. Onedr0p subsequently
adopted CR-based topology, separate local and replicated storage classes, and
volume-group snapshots. Bjw-s made `miroir-local` its default and later added
explicit storageClass choices. [Onedr0p migration][o-miroir],
[topology CRs][o-miroir-topology], [group snapshots][o-group-snapshot],
[bjw-s deployment][b-miroir], [default class][b-miroir-default],
[explicit classes][b-storage-classes].

Their final durability choices differ: onedr0p's two-replica slow class uses
`quorum: freeze`; bjw-s's replicated class uses `last-man-standing`. Both also
use single-replica local classes. The storage-class name alone therefore does
not establish what survives a node or disk failure.

**For this cluster:** this is a storage architecture option, not an upgrade to
local-path-provisioner. It introduces CSI, snapshots, node/device topology and
host requirements such as the references' DRBD setup. One node cannot provide
node redundancy. Keep simple local volumes if that fits, but supply independent
backups; decide about CSI when snapshots, migration or multiple nodes justify it.

### Application volumes now encode deploy or restore behavior

Onedr0p converted persistent apps to StatefulSets with restore-backed claim
templates on 25 November. The new shared component creates a Kopiur `Restore`
using `target.populator: {}`. Each claim template points to that Restore using
`dataSourceRef`; the app remains Pending while its data is populated. A
`SnapshotPolicy` backs up the resulting `config-${APP}-0` claim. This replaced
the shared component's explicitly created PVC.
[First app conversion][o-stateful-restore], [restore component and explanation][o-restore-docs].

`sourcePathOverride: /pvc/${APP}` keeps the backup identity compatible with the
old claim names. `onMissingSnapshot: Continue` permits the same manifests to
deploy an app for the first time with empty storage. That policy must be a
conscious choice: an absent backup can otherwise look like a successful but
empty recovery. A follow-up added `podManagementPolicy: Parallel` for unready
StatefulSet upgrades. [Upgrade follow-up][o-stateful-parallel].

**For this cluster:** adopt the recovery design before the specific controller.
The reference path relies on compatible CSI/snapshot and population support;
the current local-path provisioner and static media PV cannot acquire that by
adding this component. Choose a file-level backup/restore procedure or a storage
migration, test a restore to a fresh volume, and decide whether missing backups
should stop important applications. Retain policies are not backups.

### Backup placement and cache budgets became operational concerns

Onedr0p moved Kopiur's repository to S3 on the NAS in July; bjw-s later moved
to S3 and then replaced Garage with the NAS's S3 service. Onedr0p corrected
mover cache budgets because Kopia's default budgets could exceed the entire
cache PVC, shortened maintenance epochs, centralized movers in the operator
namespace, and added nightly snapshot verification. Bjw-s already had scheduled
verification at the July baseline and retains it. [NAS repository][o-backup-s3], [cache budget fix][o-cache],
[metadata budget correction][o-cache-metadata], [central execution][o-central-movers],
[nightly verification][o-backup-verify], [bjw-s S3][b-backup-s3],
[NAS backend replacement][b-nas-s3].

**For this cluster:** make capacity, retention, verification, key recovery and
restore time part of the backup choice. Keep a recoverable copy outside the host;
NAS storage still needs a decision about offsite failure coverage. Verify data
restoration rather than relying solely on successful upload jobs. If using the
Kopiur examples, recalculate cache space for content, metadata and index blobs
instead of copying a PVC size.

### Postgres recovery uses database backups rather than volume snapshots

Bjw-s introduced reusable CNPG configuration in October and migrated Forgejo's
database in November. Onedr0p added Barman Cloud plugin backups and a reusable
CNPG component on 28 November. Both use a permanent `bootstrap.recovery`
configuration, an S3 `ObjectStore`, scheduled base backups and WAL archiving.
[Bjw-s CNPG component][b-cnpg], [Forgejo migration][b-forgejo-db],
[onedr0p plugin][o-cnpg-backup], [shared component][o-cnpg-component].

The important distinction is lifecycle: recovery acts when creating a database,
not on every Flux reconcile. Onedr0p supplies a temporary `initdb` component for
a new database with no backup, then removes it after a backup exists. It alerts
if that first-deploy override remains. Major versions archive into separate
prefixes because `pg_upgrade` starts a new WAL history. Its later image catalog
separates major selection from each application's manifests.
[Recovery procedure][o-cnpg-docs], [image catalog][o-cnpg-catalog].

**For this cluster:** useful when an app needs Postgres. Do not treat all state
as interchangeable PVC files, automate database major upgrades as ordinary image
bumps, or copy a two-instance/required-anti-affinity configuration onto one node.
Record first initialization, recovery and major-upgrade procedures separately.

## Workload packaging and security

### App template now owns more related resources

In September, bjw-s moved many separate ExternalSecret and CiliumNetworkPolicy
files into app-template values under `externalSecrets` and `networkpolicies`.
A follow-up used `controller:` to derive policy selectors instead of repeating
controller labels. The resulting app definition groups the deployment,
credentials references, routes and policies together.
[Resource consolidation][b-app-template], [selector simplification][b-app-selectors].

**For this cluster:** when adding app-template workloads, use a small consistent
example built against its selected schema rather than July-era scaffolding.
Render the result to check Secret names and selectors. Plain resources remain
reasonable where they are clearer. External Secrets is optional here: SOPS is
already configured and does not require adding a second secrets backend.

### Namespace security and runner isolation became explicit

On 2 November, bjw-s introduced a MutatingAdmissionPolicy that defaults ordinary
namespaces to Pod Security `baseline`. Follow-ups preserved explicitly set
enforcement labels and added provenance to transition between injected enforce
and audit labels. System namespaces are excluded, and selected infrastructure
namespaces have exceptions. Forgejo's runner moved into a dedicated namespace.
[Initial policy][b-pss], [preserve explicit labels][b-pss-explicit],
[transition fix][b-pss-transition], [runner isolation][b-runner].

Both references also added gVisor for workloads such as automated PR review
runners. [Onedr0p runtime][o-gvisor], [bjw-s runner sandbox][b-gvisor].

**For this cluster:** explicit namespace PSS labels are a simpler starting point
than an admission mutation policy. Audit workloads and record exceptions before
enforcing. Use a separate namespace and restricted credentials/network access
if adding CI that executes repository code. A Talos system extension or
RuntimeClass example does not by itself install a compatible runtime on NixOS.

### Reloader uses annotation based restarts

Onedr0p and the template switched Reloader to `reloadStrategy: annotations` on
25–26 November. This is worth carrying into future app scaffolding where Secret
or ConfigMap changes need a pod restart. [Onedr0p change][o-reloader],
[template change][t-reloader].

**For this cluster:** no Reloader is installed yet. Add it only alongside a need
for reloads, opt in the affected workloads, and inspect its interaction with
Helm/GitOps drift management. The strategy choice is the setup change; the chart
version is incidental.

### Reusable Valkey replaces an unnecessary database operator

Bjw-s replaced the Dragonfly operator with a reusable app-template Valkey
component in November. It includes a bounded memory budget, health probes, a
persistent RDB volume, exporter and network policies. [Replacement][b-valkey].

**For this cluster:** a useful counterexample to adding operators for every
dependency. If an app only needs one small Redis-compatible service, compare a
plain chart/component with an operator. Decide whether it is a disposable cache
or durable data: the example uses periodic RDB snapshots and disables AOF, which
is a specific durability tradeoff.

### Identity provisioning has its own lifecycle and recovery needs

Bjw-s migrated Kanidm to the Kaniop operator in August, then reworked
provisioning in October. It draws provisioning resources from a separate Git
repository, keeps app OAuth client declarations near their workloads, and uses
External Secrets `PushSecret` resources to publish generated credentials to
1Password for consumers outside the cluster. It also added an operator-managed
backup schedule with retention. [Operator migration][b-kanidm],
[provisioning separation][b-identity-provision], [backup schedule][b-identity-backup].

**For this cluster:** conditional value when several applications need SSO.
Choose where identities and client credentials are authoritative and how to
recover them; do not make access to every service depend on an unrecoverable
identity volume. Adding an operator, a secrets backend and a second repository
is an architectural choice, not necessary scaffolding for the first application.

## Bootstrap and validation

### Bootstrap validation became much closer to a real rebuild

The template replaced CUE validation with Pydantic in July, published a JSON
Schema in September, and grew both render tests and an actual QEMU Talos
bootstrap test. Later fixes cover overlapping/reserved addresses, install disk
selection, SSH deploy-key handling, node registration before CNI readiness,
live-cluster bootstrap guards and validating generated machine configuration.
[Validator replacement][t-pydantic], [published schema][t-schema],
[bootstrap coverage][t-e2e], [node readiness and disk fixes][t-bootstrap-hardening],
[live-cluster guard][t-bootstrap-guard].

**For this cluster:** keep the existing bootstrap order: API, Cilium, node Ready,
Operator, SOPS key/CRD, Instance. It already reads the same chart artifacts and
values as Flux and skips deployed releases. The transferable improvement is a
repeatable disposable NixOS/k3s bootstrap and restore check, rather than adopting
the template generator or Talos test harness wholesale.

### CI increasingly validates rendered desired state

Onedr0p consolidated CI and later added a full `flate test` job. Its workflow
explicitly avoids relying solely on changed-app rendering because the root
FluxInstance layer and shared components also need coverage. The template added
validation of Gateway, HTTPRoute and DNSEndpoint resources and prevented Flux
substitution from silently reading the caller's environment. CI also scopes
permissions and disables persisted checkout credentials.
[CI consolidation][o-ci], [Flate test gate][o-flate-ci],
[route schemas][t-route-validation], [environment isolation][t-envsubst].

**For this cluster:** `flate.nix` and the dev shell are already present, but
[`pull-checks.yaml`](../../.github/workflows/pull-checks.yaml) currently runs Nix
checks rather than Flate. Add full Flux render/schema validation for the local
root and child layout, with deliberate substitution inputs. Keep Nix module and
formatting checks as separate coverage. Report rendering failures before merge,
not after a controller has applied the commit.

### Secret and administrative file handling gained guards

The template added an encryption-status check for committed `*.sops.*` files
and protected generated administrative configs. The guard requires actual
encrypted values, not just SOPS metadata; a follow-up handles large encrypted files.
Bootstrap uses temporary files and restrictive permissions for sensitive
outputs. [Secret guards][t-secrets], [large-file correction][t-sops-large].

**For this cluster:** add a lightweight check to prevent a plaintext file with a
`.sops.yaml` suffix from being committed. Keep the age identity outside Git and
verify recovery of it alongside the data backups. This extends the existing
SOPS workflow without introducing a secrets service.

### Dependency automation changed along with manifest formats

Onedr0p switched from a self-hosted Renovate workflow to the Mend app in October,
then changed automerge from branches to PRs with tests respected. It reduced
rebasing to conflicted branches because its branch rules do not require every
PR to be rebased on current main. [Hosting change][o-renovate-app],
[PR automerge][o-renovate-pr], [rebase policy][o-renovate-rebase].

The inline chart conversion needed extractor support too. Onedr0p explicitly
added a temporary regex until the hosted service ran Renovate 45.2.0; the
template retains a regex manager. Native extraction in
[Renovate 45.2.0](https://github.com/renovatebot/renovate/blob/45.2.0/lib/modules/manager/flux/extract.ts)
does handle `HelmRelease.spec.chart.kind: OCIRepository`, including separate tag
and digest fields. The upstream workaround should therefore not be copied
unconditionally. [Temporary workaround][o-inline-renovate],
[template extraction rule][t-inline].

**For this cluster:** the self-hosted workflow selects `latest`, and the Flux
manager scans Kubernetes YAML, which fits the native support. Verify the actual
runtime version and dependency extraction in a dry run. The pinned
[OCI preset 2.1.0](https://github.com/home-operations/renovate-presets/blob/2.1.0/managers/oci.json5)
only matches `oci://registry/path:version` strings; it does not replace native
extraction of the separate `ref.tag` and `ref.digest` fields. The local automerge
rules still use branches. Consider PR-based automerge once full manifest checks
are required, and keep the existing grouping of the two Flux charts and manifest
bundle. A controller chart migration and its update automation are one change.

## Operational options for a larger cluster

### Observability changed architecture and bounded resource use

On 25 November, onedr0p replaced kube-prometheus-stack and a separate VictoriaLogs
release with `victoria-metrics-k8s-stack`, retaining a separate Grafana operator
and Prometheus CRDs with conversion support. It added bounded Hubble labels,
longer flow history, 120-day metrics/log retention, and backups for the metrics
and logs volumes. Bjw-s retained its Prometheus-based stack.
[Stack migration][o-victoria], [Hubble enablement][o-hubble],
[label cardinality fix][o-hubble-labels], [retention][o-retention],
[observability backups][o-o11y-backup].

**For this cluster:** choose monitoring and log storage by resource budget and
questions to answer. Start with service health, disk/capacity, Flux failures and
backup failures. Hubble is useful when validating policies, but copying 120-day
retention or every flow label would be a capacity decision. The history offers
two viable stack designs, not a consensus migration to VictoriaMetrics.

### Registry caching moved outside the cluster

Bjw-s deployed Zot on the NAS and made Talos use it as a pull-through source in
August. Onedr0p later added its NAS Zot registry to Spegel's mirrors. This can
reduce repeated external pulls and make cached images available independently
of cluster storage. [NAS registry][b-zot], [pull-through configuration][b-zot-pull],
[Spegel integration][o-zot].

**For this cluster:** conditional value as rebuilds and workloads grow. Keep
bootstrap-critical image availability and direct-upstream fallback in the design;
a registry dependent on the cluster it must rebuild can create a dependency
cycle. Map configuration to k3s/containerd rather than copying Talos documents.

### Talos configuration and maintenance became more structured

The template replaced talhelper with topf in July. Both home-ops references split
monolithic machine configs into shared, role and node layers and adopted newer
multi-document Talos configuration. Onedr0p later consolidated secret generation
around a secrets bundle in 1Password and validates rendered machine configs in
CI. The template added etcd snapshots, offline admin-config renewal, safer
bootstrap/reset tasks, and an optional API VIP for one controller.
[topf migration][t-topf], [onedr0p composition][o-talos-composition],
[bjw-s migration][b-talos], [secrets bundle][o-talos-secrets],
[machine validation][o-talos-validation], [etcd snapshot task][t-etcd-snapshot],
[credential renewal][t-renew], [optional VIP][t-vip].

**For this cluster:** the useful lessons are explicit role boundaries, one source
for bootstrap and running configuration, a tested datastore snapshot/recovery
procedure and renewable administrative access. Talos-specific tools and machine
documents do not apply to the existing NixOS module. The single-node VIP
optionalization also reinforces avoiding multi-node HA machinery without a need.

## Experiments and changes to avoid copying automatically

| Experiment or change | What the history actually shows | Implication here |
| --- | --- | --- |
| Talos native BGP anycast for the Kubernetes API | Introduced in July, replaced with the Cilium API LoadBalancer on 2 August. [Revert][o-anycast-revert] | Do not describe native anycast as the retained reference architecture. |
| Cilium veth instead of netkit | Switched and reverted on 19 July. [Switch][o-veth], [revert][o-netkit] | A short experiment is not a reason to change this cluster's datapath. |
| Chorus replication of the Kopiur repository to R2 | Added and removed on 10 September. [Revert][o-chorus-revert] | There is no retained offsite replication design to borrow from that experiment. |
| CrowdSec at the external Gateway | Added in October, removed on 5 November. [Removal][o-crowdsec-remove] | Optional application protection, not an established baseline from this reference. |
| Talos image signature verification | Added and reverted on 26 November. [Revert][o-signatures-revert] | Do not count this as retained supply-chain hardening. |
| Removing defaults and shortening manifests | Both repos remove redundant fields; bjw-s also normalizes `wait` | Review resulting behavior and installed API defaults before simplifying local manifests. |
| Ceph key rotation and separate CSI drivers | Onedr0p changed CephX keys/ciphers and adopted a separate CSI driver chart. [Driver migration][o-ceph-csi], [cipher changes][o-ceph-ciphers] | Material for a Ceph operator; not applicable to this cluster's local-path storage. |
| Automated AI PR reviewers | Both repos iterated on tools, approvals, credentials and sandboxing | Borrow isolation and evidence checks only if adding this workflow; it is not required cluster infrastructure. |

## Suggested order of follow up work

1. **Make the existing foundation recoverable and private where intended.** Resolve
   config/datastore backup and restore, HTTPS/issuer/DNS, and the first workload's
   network access. Use the existing [configuration decisions](../../kubernetes/TODO.md)
   as the implementation checklist.
2. **Make changes reviewable before applying them.** Add a full Flate render gate
   and encrypted-file checks, then strengthen any dependencies that rely on a
   Helm install actually being healthy.
3. **Pilot the newer Flux source model.** Add source-watcher and one app artifact;
   preserve paths, optional components and the Git recovery route. Move the root
   sync path and Flux app directories only as separate, inventory-aware changes
   if that simplification is wanted.
4. **Choose stateful application patterns when adding those applications.** Keep
   plain local storage with tested file restores, or deliberately migrate to CSI
   before adopting the snapshot/populator examples. Introduce CNPG recovery when
   Postgres is needed.
5. **Add scale-dependent services when their need is concrete.** Monitoring,
   registry caching, replicated storage, extra runtimes and automated runners all
   carry operating costs. Use the referenced implementations as options with
   different assumptions, rather than as one combined target architecture.

## Repeating the comparison

Preserve the reference checkout baselines. Fetch or clone upstream history
separately, freeze the endpoint SHA, and compare `baseline..endpoint` rather than
filtering only by dates. The latter can miss commits with old author timestamps.
For example, against a separate clone of onedr0p/home-ops:

```sh
git log --reverse --format='%H %aI %cI %s' \
  aa6275110d6a0fb4af6ebbbda617117ba0724899..93b48145b78a5c909c19e88587d33077de383f31
git diff --stat \
  aa6275110d6a0fb4af6ebbbda617117ba0724899 \
  93b48145b78a5c909c19e88587d33077de383f31
git show <interesting-commit> -- <affected-path>
```

Check subsequent commits and the endpoint file before recommending an adoption.
The source ledger uses both timestamps to make date differences visible. This
review concerns configuration declared in Git; it does not establish the health
of either upstream's live cluster or this cluster.

[o-watcher]: https://github.com/onedr0p/home-ops/commit/2c553c03126a5a0a83cc214aac38b11a4341dc98
[o-artifacts]: https://github.com/onedr0p/home-ops/commit/2abd126028445e44643926fcddf7992254e233c4
[o-artifact-namespaces]: https://github.com/onedr0p/home-ops/commit/63c54c8d76ea45570711ca378d4059b42901d4f3
[o-instance-directory]: https://github.com/onedr0p/home-ops/commit/071e027b769f3ac830469a292dd1b9f3f76bb77d
[o-direct-sync]: https://github.com/onedr0p/home-ops/commit/31d958f85782a4ebdbbc9e190adbaee5fc3dd8d8
[o-orphan]: https://github.com/onedr0p/home-ops/commit/7c962f3cce2d7494570973d9238be0a3d95b68e0
[o-storage-dependencies]: https://github.com/onedr0p/home-ops/commit/d5ad5518c14009c277fbfbd594bc97310d37a7bd
[o-kopiur-crds]: https://github.com/onedr0p/home-ops/commit/07f2bce7cb207de545958c3bbad8b597add8359a
[o-snapshot-crds]: https://github.com/onedr0p/home-ops/commit/5ac44419504591e78cf5e5c5a263315fb167eb84
[o-availability]: https://github.com/onedr0p/home-ops/commit/a8a502ff1c24395d3c7375b2d1d3876af549f013
[o-cnpg-ready]: https://github.com/onedr0p/home-ops/commit/fe6f6b7af63adade74d3af9a8d795a0e63060287
[o-size]: https://github.com/onedr0p/home-ops/commit/ca228cc176166b364936efe1bf25ebc3e8b6b19c
[o-inline]: https://github.com/onedr0p/home-ops/commit/b67c611ba6edc7f5e2a9e08ffc2fcbed750dee2d
[o-inline-renovate]: https://github.com/onedr0p/home-ops/commit/3f8d30b892aa23aa24a7e432d234b744cac4f46c
[o-no-nodeports]: https://github.com/onedr0p/home-ops/commit/a23f9a6fa2dface27aeaf572ac0aa859a51589cd
[o-gateway-timeouts]: https://github.com/onedr0p/home-ops/commit/8f3b223d1b77563d218ac0fa21d076532012d0ee
[o-gateway-idle]: https://github.com/onedr0p/home-ops/commit/4ff37af7663712c1e47b7bd792e8660aa88286ff
[o-gateway-retry]: https://github.com/onedr0p/home-ops/commit/4bc0af47dd0fc734fb25e4f59c9f26873b098dd3
[o-miroir]: https://github.com/onedr0p/home-ops/commit/5e0c9f014935772a8c12d70d78b76c4990d12c54
[o-miroir-topology]: https://github.com/onedr0p/home-ops/commit/4c84e547366ad81a9e5955662851f55a78fc007e
[o-group-snapshot]: https://github.com/onedr0p/home-ops/commit/2e0c80526ed52856aa59910c1216af0f4e74ac8c
[o-stateful-restore]: https://github.com/onedr0p/home-ops/commit/9ccbadf2998793687699045276c93e210c970795
[o-restore-docs]: https://github.com/onedr0p/home-ops/commit/3847d3c797285383bf3e147426e30de1cea6f0a5
[o-stateful-parallel]: https://github.com/onedr0p/home-ops/commit/dbbdef4b90488ba737041bc1511f1e96d1a58d3a
[o-backup-s3]: https://github.com/onedr0p/home-ops/commit/cf7a2c42651b958d9e5d2c3b9de7c0bfcb479ce0
[o-cache]: https://github.com/onedr0p/home-ops/commit/832531ccf06709eb00faa71c5804918c03c4c00f
[o-cache-metadata]: https://github.com/onedr0p/home-ops/commit/d061aa4de727b0a4592274d498911d05322a96eb
[o-central-movers]: https://github.com/onedr0p/home-ops/commit/dc69f05f2135af280708a52b41a3a2acefb810f1
[o-backup-verify]: https://github.com/onedr0p/home-ops/commit/9195fbd3f2f668839ffc50a29af6f8f9848b1819
[o-cnpg-backup]: https://github.com/onedr0p/home-ops/commit/90f4477a969e75bf97935df9f402f89805c0b3ab
[o-cnpg-component]: https://github.com/onedr0p/home-ops/commit/94f8a0f3216f71c60f91fe502eae27a83dbced69
[o-cnpg-docs]: https://github.com/onedr0p/home-ops/commit/281b3c8310a924c38828e73975f5773b3cc4b9c1
[o-cnpg-catalog]: https://github.com/onedr0p/home-ops/commit/9ecfa0168645686488310c19c681275532e5d80b
[o-gvisor]: https://github.com/onedr0p/home-ops/commit/218b7a38fbf388789c535b27e576789796100711
[o-reloader]: https://github.com/onedr0p/home-ops/commit/e963d38167f0f34cc468fd6096108dcffdceaad1
[o-ci]: https://github.com/onedr0p/home-ops/commit/9eecc717103e0f52ad49641eee01820d7378b670
[o-flate-ci]: https://github.com/onedr0p/home-ops/commit/ca1017743e6239602fd745aab1d627fd1a9ec485
[o-victoria]: https://github.com/onedr0p/home-ops/commit/f15ee50892da2491b26cb4864c423bdf729a030d
[o-hubble]: https://github.com/onedr0p/home-ops/commit/69a905b758b3044c14bc4d5f14b064ef20f4a765
[o-hubble-labels]: https://github.com/onedr0p/home-ops/commit/a333fafc1d82630ec4d1c16600095edc0dcb3cd6
[o-retention]: https://github.com/onedr0p/home-ops/commit/3743dee550b7fd2738337252f0b98957d7a8909a
[o-o11y-backup]: https://github.com/onedr0p/home-ops/commit/8b6210cbd824781a4139af0ef90d8ddecff51e0b
[o-zot]: https://github.com/onedr0p/home-ops/commit/ef4186cb039e77871cd8529367a59ebe6a98a2a6
[o-talos-composition]: https://github.com/onedr0p/home-ops/commit/cccc8a0cd7e14fe7dbf57a0565ee497509a33337
[o-talos-secrets]: https://github.com/onedr0p/home-ops/commit/adb3766a74f21da803685c4fad1f7dbc3cc92695
[o-talos-validation]: https://github.com/onedr0p/home-ops/commit/07c17b07f8177c288d360d9aa3f583ea107e1064
[o-anycast-revert]: https://github.com/onedr0p/home-ops/commit/f9efdf55b3a1e421dcd6a642371bdcd5ad23df4f
[o-veth]: https://github.com/onedr0p/home-ops/commit/c7e18f2c7bc1ef02f314e81a5e552c17f259cc36
[o-netkit]: https://github.com/onedr0p/home-ops/commit/9e02025f5f1b6f8fcd9f7eaf052113ee8715b11b
[o-chorus-revert]: https://github.com/onedr0p/home-ops/commit/3c6871a93e31d13a41b5d427543ddbf30df72f11
[o-crowdsec-remove]: https://github.com/onedr0p/home-ops/commit/7d4ca896375849eaf4f1cbad03b88d405ee02297
[o-signatures-revert]: https://github.com/onedr0p/home-ops/commit/4e7cf4b28211e8c2e26a7aeb6d870cf6fd01ddfc
[o-ceph-csi]: https://github.com/onedr0p/home-ops/commit/7e7f80d0c634571182251661a97c64c2933bb4ec
[o-ceph-ciphers]: https://github.com/onedr0p/home-ops/commit/079ea76ac51a64e53200bc64abd5d055b5a832b7
[b-wait]: https://github.com/bjw-s-labs/home-ops/commit/1f03bd5158a2ece16a2055a9b82521a50e927869
[b-kopiur-dependency]: https://github.com/bjw-s-labs/home-ops/commit/7da2deda8351b18f691d8949cba67a16f7655f3a
[b-kanidm]: https://github.com/bjw-s-labs/home-ops/commit/c1153cc93b53820a8a59f04f8a25d7421bcdea3a
[b-etcd]: https://github.com/bjw-s-labs/home-ops/commit/904940dc8393f66b9362bf8c9e79e9eb2b7b8e36
[b-netpol]: https://github.com/bjw-s-labs/home-ops/commit/961d010e495da8448d3087704b09583c6e22c92f
[b-downloads-netpol]: https://github.com/bjw-s-labs/home-ops/commit/53d3b8d3e8957b49effbd2b5b6328d49df7fe02c
[b-miroir]: https://github.com/bjw-s-labs/home-ops/commit/ba131df23a04c91c2b5e560ab77c931161122f6e
[b-miroir-default]: https://github.com/bjw-s-labs/home-ops/commit/1ae9d835bbf0de6cd7f917b67b1f3d3609e67bad
[b-storage-classes]: https://github.com/bjw-s-labs/home-ops/commit/05d3ac0675014aeece8f41335bc7b05e0d653b01
[b-backup-s3]: https://github.com/bjw-s-labs/home-ops/commit/213ea133044217d535c1919017e9cae41ac64253
[b-nas-s3]: https://github.com/bjw-s-labs/home-ops/commit/fc69c19e181581f3c0151beac4d9b186eab68ea8
[b-cnpg]: https://github.com/bjw-s-labs/home-ops/commit/11524e983e3cf37937602aeb2c566d0dc5165144
[b-forgejo-db]: https://github.com/bjw-s-labs/home-ops/commit/7f5fc3f2c1eea654b01c355560f6ce628b2f8230
[b-app-template]: https://github.com/bjw-s-labs/home-ops/commit/3a66d334d31736b27f15d85d5facc888ed3e9637
[b-app-selectors]: https://github.com/bjw-s-labs/home-ops/commit/947fb15b8249cbddfb23dacef78ed7348c5c8e09
[b-pss]: https://github.com/bjw-s-labs/home-ops/commit/56e22d84ee6066cdd5e183b7918edc387ebe4a9f
[b-pss-explicit]: https://github.com/bjw-s-labs/home-ops/commit/6735a55f327bc157b920c0690f126d91e8061721
[b-pss-transition]: https://github.com/bjw-s-labs/home-ops/commit/fba4c356f24d60a01a92b8dde6ca7423d7ad6870
[b-runner]: https://github.com/bjw-s-labs/home-ops/commit/619e2d8622d9384cf4b49786125e1b9856d21bfe
[b-gvisor]: https://github.com/bjw-s-labs/home-ops/commit/8fe97c1b42e9fe787b751156cb172f8a9f54e0c2
[b-valkey]: https://github.com/bjw-s-labs/home-ops/commit/ddae4fe191710ee1b0ac25c3c3ce9d9e5bd4aec6
[b-zot]: https://github.com/bjw-s-labs/home-ops/commit/11b9388db77795bdef8b9d9dd3508b0f60862b47
[b-zot-pull]: https://github.com/bjw-s-labs/home-ops/commit/822443a0c0aa1e2e10c8dbfb965e3c314f69c487
[b-talos]: https://github.com/bjw-s-labs/home-ops/commit/d5787bbc2ed305bf368fc2503f0cd49e3adb3ce8
[t-artifacts]: https://github.com/onedr0p/cluster-template/commit/6c14b35d5c63473bfbf1e66789a1405d06661387
[t-artifact-namespaces]: https://github.com/onedr0p/cluster-template/commit/b1b97be2f61e5a16b3dde03d58260e26830bc3a4
[t-direct-sync]: https://github.com/onedr0p/cluster-template/commit/8b88e71056124792863cfde66f17d57e03418d8b
[t-patch-order]: https://github.com/onedr0p/cluster-template/commit/580710091b17d89763f25bc55ccfe9610a4a7f4f
[t-monitoring-crds]: https://github.com/onedr0p/cluster-template/commit/119cfa9a3a8ebe88ad896539d588feb4283389ab
[t-size]: https://github.com/onedr0p/cluster-template/commit/31b1eae1f288004e3b48d3efaa22e5d5b59788d8
[t-inline]: https://github.com/onedr0p/cluster-template/commit/745d8f2c4cf85d7cef818473f7c8a2cab3ded5bc
[t-git-provider]: https://github.com/onedr0p/cluster-template/commit/f06fee815b4e8e47dad429a36b1f2f54bc1fa3ff
[t-cloudflare]: https://github.com/onedr0p/cluster-template/commit/e393b81888ba61ccb4fef0521c7368606eb876d6
[t-custom-issuer]: https://github.com/onedr0p/cluster-template/commit/6478ab4190df6d01e561f806b33c09156f2c0024
[t-webhook]: https://github.com/onedr0p/cluster-template/commit/8accd7f90d44d8e5247d3a4ebb5306f8c14c71a8
[t-internal-ca]: https://github.com/onedr0p/cluster-template/commit/18cf1ae4901ae598202b4e2f6d9d57920027860b
[t-no-nodeports]: https://github.com/onedr0p/cluster-template/commit/725fbadd1527ff83d986a6445c53d2080759d19e
[t-dns-nodeports]: https://github.com/onedr0p/cluster-template/commit/eb08254e8ad0ee989c0079859994711417b84cf5
[t-nodeports-class]: https://github.com/onedr0p/cluster-template/commit/30081ae7826d42b69e9d26823ac8cc30310bcb78
[t-address-pool]: https://github.com/onedr0p/cluster-template/commit/7b6b7bace9da57c4cba82296e6ebea51d9b5b5a4
[t-announce]: https://github.com/onedr0p/cluster-template/commit/21a2155007768529e1a87da737022c4044c42ea0
[t-cilium-v2]: https://github.com/onedr0p/cluster-template/commit/348c4f8a1855637e5c7b23d36d06d6915659e879
[t-reloader]: https://github.com/onedr0p/cluster-template/commit/c35797499cebfaf5942b4250d2229efd02968ae1
[t-pydantic]: https://github.com/onedr0p/cluster-template/commit/80fe63e7d09722f14e97df92257c65f7c0dbbd75
[t-schema]: https://github.com/onedr0p/cluster-template/commit/a849011cb58ceef2038da46b6f1524bb07571165
[t-e2e]: https://github.com/onedr0p/cluster-template/commit/9d44f227dab91b751f10628ad23c4adab950074e
[t-bootstrap-hardening]: https://github.com/onedr0p/cluster-template/commit/304fd8fdf7976c41b559f371342b625c52c991b4
[t-bootstrap-guard]: https://github.com/onedr0p/cluster-template/commit/2d75c212338656ac2edb6d4a59248cb3912fe05d
[t-route-validation]: https://github.com/onedr0p/cluster-template/commit/a29a8476fa412391ce12e4f69085c4ff4cff1401
[t-envsubst]: https://github.com/onedr0p/cluster-template/commit/a94b791c0398e1dec03ef6893e3dfeff933779a4
[t-secrets]: https://github.com/onedr0p/cluster-template/commit/0a478a360c40db13f2e28cb3bb8090f4be339ba0
[t-sops-large]: https://github.com/onedr0p/cluster-template/commit/900a4426f5b7cafc49eb5201d75bc05cc53850bf
[t-topf]: https://github.com/onedr0p/cluster-template/commit/4dd0dab1bf9d2bc3b1de60abec7d14ef39a08d41
[t-etcd-snapshot]: https://github.com/onedr0p/cluster-template/commit/d1dbdccba36f49f9807e517663045f0906b0771c
[t-renew]: https://github.com/onedr0p/cluster-template/commit/a84ee68bc5ab984a170f00c23e93ddb832e25e7f
[t-vip]: https://github.com/onedr0p/cluster-template/commit/8e37b2d4ebadd422a52a7014b01037887d92e08e
[b-wireguard]: https://github.com/bjw-s-labs/home-ops/commit/6b43ef247f082a39a956748b3a1e4f47431b35e0
[b-public-edge]: https://github.com/bjw-s-labs/home-ops/commit/ae6c8f5dc66dcc7ab8d1b976013bcbb522f80d0e
[b-identity-provision]: https://github.com/bjw-s-labs/home-ops/commit/832b50586ca26f00eaee3f6a65e5e974bd29c486
[b-identity-backup]: https://github.com/bjw-s-labs/home-ops/commit/d9b3d8e63d4f2c511d6d572ad7c9174fac3dfb97
[o-renovate-app]: https://github.com/onedr0p/home-ops/commit/3f4e7a5acfed736255b3efaa114e5f64c3f5f4b4
[o-renovate-pr]: https://github.com/onedr0p/home-ops/commit/f5f12511246a7f2a12f04cd832c62a9e4b5d4816
[o-renovate-rebase]: https://github.com/onedr0p/home-ops/commit/49e9dc9ab927e8b1b315084d7dbfda22c6924368
