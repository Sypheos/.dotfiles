{ config, lib, pkgs, ... }:
let
  sshDir = "${config.home.homeDirectory}/.ssh";
  authKey = "${sshDir}/id_rsa";
  signingKey = "${sshDir}/id_rsa_signing";
  signingPubKey = "${signingKey}.pub";
  allowedSigners = "${sshDir}/allowed_signers";
  passCli = "${pkgs.proton-pass-cli}/bin/pass-cli";
  jq = "${pkgs.jq}/bin/jq";

  # Auth keys are generated per machine. This is interactive on purpose so
  # ssh-keygen prompts for a passphrase; activation must never do this.
  bootstrapAuthKey = pkgs.writeShellApplication {
    name = "bootstrap-ssh-auth-key";
    runtimeInputs = with pkgs; [ coreutils openssh ];
    text = ''
      if [ -f "${authKey}" ]; then
        printf 'Auth key already exists at %s; nothing to do.\n' "${authKey}"
        exit 0
      fi
      mkdir -p "${sshDir}"
      chmod 700 "${sshDir}"
      ssh-keygen -t rsa -b 4096 \
        -C "${config.home.username}@$(uname -n)-auth" \
        -f "${authKey}"
      printf '\nAdd this public key to your Git host:\n'
      cat "${authKey}.pub"
      printf '\nUnlock it for this session with: ssh-add %s\n' "${authKey}"
    '';
  };
in
{
  home.packages = [ bootstrapAuthKey ];

  home.activation.ensureSshKeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    umask 077
    ${pkgs.coreutils}/bin/mkdir -p "${sshDir}"
    ${pkgs.coreutils}/bin/chmod 700 "${sshDir}"

    for key in "${authKey}" "${signingKey}"; do
      if [ -f "$key" ]; then
        ${pkgs.coreutils}/bin/chmod 600 "$key"
      fi
    done

    if [ ! -f "${authKey}" ] && [ ! -f "${authKey}.pub" ]; then
      printf 'No auth SSH key found. Run: bootstrap-ssh-auth-key\n' >&2
    fi

    # Restore the signing key from Proton Pass when either half is missing.
    # This runs at activation time, so no key material reaches /nix/store.
    # pass-cli's default kernel keyring backend fails in graphical sessions;
    # use GNOME Keyring's D-Bus backend when a session bus is available.
    if [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
      export PROTON_PASS_LINUX_KEYRING=dbus
    fi

    if [ ! -f "${signingKey}" ] || [ ! -f "${signingPubKey}" ]; then
      if json="$(${passCli} item view --vault-name Personal --item-title 'Signing key' --output json 2>/dev/null)"; then
        private="$(printf '%s\n' "$json" | ${jq} -r '.item.content.content.SshKey.private_key // empty')"
        public="$(printf '%s\n' "$json" | ${jq} -r '.item.content.content.SshKey.public_key // empty')"

        if [ -n "$private" ] && [ ! -f "${signingKey}" ]; then
          printf '%s\n' "$private" > "${signingKey}"
          ${pkgs.coreutils}/bin/chmod 600 "${signingKey}"
        fi
        if [ -n "$public" ] && [ ! -f "${signingPubKey}" ]; then
          printf '%s\n' "$public" > "${signingPubKey}"
          ${pkgs.coreutils}/bin/chmod 644 "${signingPubKey}"
        fi
      else
        printf 'Could not read the Signing key item from Proton Pass; log in with: pass-cli login\n' >&2
      fi
    fi

    if [ -f "${signingKey}" ] \
      && ${pkgs.openssh}/bin/ssh-keygen -y -P "" -f "${signingKey}" > /dev/null 2>&1; then
      printf 'Warning: %s has no passphrase; add one with ssh-keygen -p.\n' "${signingKey}" >&2
    fi

    if [ -f "${signingPubKey}" ]; then
      key="$(${pkgs.coreutils}/bin/cut -d' ' -f1,2 "${signingPubKey}")"
      printf '* namespaces="git" %s\n' "$key" > "${allowedSigners}"
      ${pkgs.coreutils}/bin/chmod 644 "${allowedSigners}"
    else
      printf 'No signing public key available; commit signing will not verify locally.\n' >&2
    fi
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = lib.optional pkgs.stdenv.hostPlatform.isDarwin "~/.orbstack/ssh/config";
    settings."*" = {
      AddKeysToAgent = "yes";
      IdentityFile = "~/.ssh/id_rsa";
    } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      UseKeychain = "yes";
    };
  };
}
