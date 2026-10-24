{ config, lib, pkgs, ... }:
let
  helmPlugins = with pkgs.kubernetes-helmPlugins; [
    helm-secrets
    helm-diff
    helm-s3
    helm-git
  ];
  helmPluginsPath = pkgs.symlinkJoin {
    name = "helm-plugins";
    paths = helmPlugins;
  };
  homebrewEnv = pkgs.writeText "upfluence-homebrew.env" ''
    HOMEBREW_GITHUB_API_TOKEN="pass://Upfluence/GHPAT/API Key"
    GITHUB_TOKEN="pass://Upfluence/GHPAT/API Key"
  '';
  homebrewPath = "${config.homebrew.prefix}/bin:${lib.makeBinPath [ pkgs.mas ]}:/usr/bin:/bin:/usr/sbin:/sbin";
  brewfile = pkgs.writeText "Brewfile" config.homebrew.brewfile;
  brewBundleEnv = lib.concatStringsSep " " (
    lib.optional (!config.homebrew.onActivation.autoUpdate) "HOMEBREW_NO_AUTO_UPDATE=1"
    ++ lib.mapAttrsToList
      (name: value: "${name}=${lib.escapeShellArg value}")
      config.homebrew.onActivation.extraEnv
  );
  brewBundleFlags = lib.escapeShellArgs (
    lib.optional (!config.homebrew.onActivation.upgrade) "--no-upgrade"
    ++ lib.optional (config.homebrew.onActivation.cleanup == "uninstall") "--force-cleanup"
    ++ lib.optionals (config.homebrew.onActivation.cleanup == "zap") [ "--zap" "--force-cleanup" ]
    ++ config.homebrew.onActivation.extraFlags
  );
in
{
  environment.variables.HELM_PLUGINS = "${helmPluginsPath}";

  environment.systemPackages = with pkgs; [
    (wrapHelm kubernetes-helm { plugins = helmPlugins; })
    postgresql.pg_config
  ];

  homebrew.taps = [
    { name = "upfluence/private-tap"; trusted = true; }
  ];

  homebrew.brews = [
    "upfluence/private-tap/okta-go-mod"
    "upfluence/private-tap/uds-psql"
    "upfluence/private-tap/uds-cqlsh"
    "upfluence/private-tap/aws-connector"
    "upfluence/private-tap/uchart"
    "upfluence/private-tap/uds-gateway"
    "upfluence/private-tap/tcurl"
    "upfluence/private-tap/thrift"
    "upfluence/private-tap/edsctl"

    "upfluence/private-tap/tbuild"
    "upfluence/private-tap/thrift-ls"
  ];

  # The private tap's credential helper is installed by Home Manager.
  system.activationScripts.homebrew.text = lib.mkForce "";
  system.activationScripts.postActivation.text = lib.mkAfter ''
    echo >&2 "Homebrew bundle..."
    if [ -f "${config.homebrew.prefix}/bin/brew" ]; then
      /usr/bin/sudo \
        --user=${lib.escapeShellArg config.homebrew.user} \
        --set-home \
        -- \
        ${pkgs.proton-pass-cli}/bin/pass-cli run \
          --env-file ${homebrewEnv} \
          -- \
          env PATH=${lib.escapeShellArg homebrewPath} \
          ${brewBundleEnv} \
          brew bundle --file=${brewfile} ${brewBundleFlags}
    else
      echo -e "\e[1;31merror: Homebrew is not installed, skipping...\e[0m" >&2
    fi
  '';
}
