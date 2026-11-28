{
  coreutils,
  kubectl,
  kubernetes-helm,
  writeShellApplication,
  yq-go,
}:
let
  kubeconfig = "/etc/rancher/k3s/k3s.yaml";
  # Read bootstrap values from the manifests Flux will later reconcile.
  # Flux Instance chart docs: https://fluxoperator.dev/docs/charts/flux-instance/
  ciliumHelmRelease = ../kubernetes/apps/kube-system/cilium/app/helmrelease.yaml;
  fluxOperatorHelmRelease = ../kubernetes/apps/flux-system/flux-operator/app/helmrelease.yaml;
  fluxInstanceHelmRelease = ../kubernetes/apps/flux-system/flux-instance/app/helmrelease.yaml;
in
writeShellApplication {
  name = "home-ops-bootstrap";
  runtimeInputs = [
    coreutils
    kubectl
    kubernetes-helm
    yq-go
  ];
  text = ''
    export KUBECONFIG=${kubeconfig}

    sopsAgeKeyFile=""
    while (($# > 0)); do
      case "$1" in
        --sops-age-key-file)
          if (($# < 2)); then
            echo "--sops-age-key-file requires a path" >&2
            exit 2
          fi
          sopsAgeKeyFile="$2"
          shift 2
          ;;
        *)
          echo "unknown argument: $1" >&2
          exit 2
          ;;
      esac
    done

    if [[ "$EUID" -ne 0 ]]; then
      echo "home-ops-bootstrap must be run as root" >&2
      exit 1
    fi

    if [[ -n "$sopsAgeKeyFile" && ! -r "$sopsAgeKeyFile" ]]; then
      echo "SOPS age key is not readable: $sopsAgeKeyFile" >&2
      exit 1
    fi

    ensure_sops_key() {
      if [[ -z "$sopsAgeKeyFile" ]]; then
        return 0
      fi

      kubectl create secret generic sops-age \
        --namespace flux-system \
        --from-file=identity.agekey="$sopsAgeKeyFile" \
        --dry-run=client \
        --output yaml \
        | kubectl apply --filename -
    }

    echo "Waiting for the Kubernetes API..."
    deadline=$((SECONDS + 120))
    until kubectl get --raw=/readyz --request-timeout=5s >/dev/null 2>&1; do
      if ((SECONDS >= deadline)); then
        echo "Kubernetes API did not become ready within 2 minutes" >&2
        exit 1
      fi
      sleep 2
    done

    release_is_deployed() {
      helm status "$1" --namespace "$2" --output json 2>/dev/null \
        | yq --exit-status '.info.status == "deployed"' >/dev/null 2>&1
    }

    workdir="$(mktemp --directory)"
    trap 'rm -rf "$workdir"' EXIT

    install_release() {
      local manifest="$1" namespace="$2"
      local release chart values
      shift 2
      release="$(yq --unwrapScalar '.metadata.name' "$manifest")"

      # Leave each deployed release under Flux's control, including partial reruns.
      if release_is_deployed "$release" "$namespace"; then
        echo "$namespace/$release is already deployed; skipping"
        return 0
      fi

      # Install the same immutable chart and values Flux will reconcile.
      chart="$(yq --unwrapScalar '.spec.chart.spec | .url + "@" + .ref.digest' "$manifest")"
      values="$workdir/$release-values.yaml"
      yq '.spec.values // {}' "$manifest" > "$values"

      echo "Bootstrapping $namespace/$release..."
      helm upgrade --install "$release" "$chart" \
        --namespace "$namespace" \
        --create-namespace \
        --values "$values" \
        "$@"
    }

    # Flux cannot start until Cilium is ready.
    install_release ${ciliumHelmRelease} kube-system --wait --timeout 10m

    kubectl wait node --all --for=condition=Ready --timeout=5m

    install_release ${fluxOperatorHelmRelease} flux-system --wait --timeout 5m

    # The key must exist before Flux creates kustomize-controller with its
    # global SOPS decryption flag.
    ensure_sops_key

    kubectl wait \
      --for=condition=Established \
      crd/fluxinstances.fluxcd.controlplane.io \
      --timeout=2m

    # FluxInstance reconciles the controllers asynchronously.
    install_release ${fluxInstanceHelmRelease} flux-system --wait=false

    echo "Bootstrap complete; Flux will reconcile the cluster asynchronously."
  '';
}
