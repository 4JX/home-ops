{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "flate";
  # TODO: Configure Renovate postUpgradeTasks to refresh hashes with nix-update
  # renovate-disabled: datasource=github-releases depName=home-operations/flate
  version = "0.8.3";

  src = fetchFromGitHub {
    owner = "home-operations";
    repo = "flate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IaeXweecguO3JPJoZOLTgsr1TBrGIpYbC0CieRLxero=";
  };

  subPackages = [ "cmd/flate" ];

  vendorHash = "sha256-sh9RIFVyJ/mPm73pOPdxFEReM4ZEO3kXaE3+dqn0ZxA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd flate \
      --bash <($out/bin/flate completion bash) \
      --fish <($out/bin/flate completion fish) \
      --zsh <($out/bin/flate completion zsh)
  '';

  meta = {
    description = "Flux resource validator and inflator";
    homepage = "https://github.com/home-operations/flate";
    changelog = "https://github.com/home-operations/flate/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    mainProgram = "flate";
  };
})
