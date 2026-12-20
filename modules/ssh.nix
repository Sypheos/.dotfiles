{ config, lib, pkgs, ... }:
let
  sshDir = "${config.home.homeDirectory}/.ssh";
  authKey = "${sshDir}/id_rsa";
  signingKey = "${sshDir}/id_rsa_signing";
  signingPubKey = "${signingKey}.pub";
  allowedSigners = "${sshDir}/allowed_signers";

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

    # The signing private key is restored from the password manager at install
    # time. Only its public key is needed for local signature verification.
    if [ -f "${signingPubKey}" ]; then
      key="$(${pkgs.coreutils}/bin/cut -d' ' -f1,2 "${signingPubKey}")"
      printf '* namespaces="git" %s\n' "$key" > "${allowedSigners}"
      ${pkgs.coreutils}/bin/chmod 644 "${allowedSigners}"
    else
      printf 'Restore %s from your password manager to enable commit signing.\n' "${signingKey}" >&2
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
