# Podinfo

**Project** · [Docs](https://github.com/stefanprodan/podinfo#readme) · [GitHub](https://github.com/stefanprodan/podinfo)

Podinfo is a sample web application used to exercise the cluster's application
access: DNS publication, certificate issuance, and routing through
[Envoy Gateway](../../network/envoy-gateway/).

Its [route](app/httproute.yaml) serves as an example of connecting an application
to the shared gateway. [ExternalDNS](../../network/external-dns/) publishes routes
attached to that gateway automatically.
Certificates are supplied through [cert-manager](../../cert-manager/cert-manager/).

**Reference** · [Podinfo chart](https://github.com/stefanprodan/podinfo/tree/master/charts/podinfo) · [Gateway API routing](https://gateway-api.sigs.k8s.io/guides/http-routing/)
