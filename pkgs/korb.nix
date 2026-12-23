{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "korb";
  # TODO: Configure Renovate postUpgradeTasks to refresh hashes with nix-update
  # renovate-disabled: datasource=github-releases depName=BeryJu/korb
  version = "2.3.4";

  src = fetchurl {
    url = "https://github.com/BeryJu/korb/releases/download/v${finalAttrs.version}/korb_linux_amd64";
    hash = "sha256-TZDMZgKf+pbUXHox2dXclUqjdEIYkY4CuT8KdzFgnrE=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/korb"
    runHook postInstall
  '';

  meta = {
    description = "Migrate Kubernetes PersistentVolumeClaims";
    homepage = "https://github.com/BeryJu/korb";
    mainProgram = "korb";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
