{ config, lib, ... }:
let
  sshDir = "${config.home.homeDirectory}/.ssh";
in
{
  programs.git = {
    enable = true;
    signing = {
      format = "ssh";
      # Passphrase-protected signing key: git asks ssh-agent to sign, using
      # the public key. Unlock once per session with:
      #   ssh-add ~/.ssh/id_rsa_signing
      key = "${sshDir}/id_rsa_signing.pub";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "Sylvain Prost";
        email = lib.mkDefault "sly.ark@proton.me";
      };
      gpg.ssh.allowedSignersFile = "${sshDir}/allowed_signers";
      url = {
        "git@github.com:".insteadOf = "https://github.com/";
      };
    };
  };
}
