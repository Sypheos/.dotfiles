{
  description = "Sylvain's cross-platform workstation configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-opencode.url = "github:NixOS/nixpkgs/d91a239ca0118ff10ee22ba54f48929c38ab8114";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, nixpkgs-opencode, home-manager }:
    let
      inherit (nixpkgs) lib;

      forSystem = system: let
        pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
      in {
        switchPersonal = pkgs.writeShellApplication {
          name = "dotfiles-switch-personal";
          runtimeInputs = with pkgs; [ nix ];
          text = ''
            exec nix run ${nix-darwin}#darwin-rebuild -- switch --flake ${self}#macos-personal "$@"
          '';
        };

        switchWork = pkgs.writeShellApplication {
          name = "dotfiles-switch-work";
          runtimeInputs = with pkgs; [ nix ];
          text = ''
            if [[ $(id -u) -ne 0 ]]; then
              printf '%s\n' 'The work profile must run as root.' >&2
              printf '%s\n' 'Run: sudo nix run ~/.dotfiles#switch-work' >&2
              exit 1
            fi

            pass_session="/Users/sly/Library/Application Support/proton-pass-cli/.session"
            if [[ -d "$pass_session" ]]; then
              /usr/sbin/chown -R sly:staff "$pass_session"
            fi

            exec nix run ${nix-darwin}#darwin-rebuild -- switch --flake ${self}#macos-work "$@"
          '';
        };

        switchArch = pkgs.writeShellApplication {
          name = "dotfiles-switch-arch";
          runtimeInputs = with pkgs; [ nix ];
          text = ''
            exec nix run ${home-manager} -- switch --flake ${self}#sly@arch-kde "$@"
          '';
        };

        bootstrap = pkgs.writeShellApplication {
          name = "dotfiles-bootstrap";
          runtimeInputs = with pkgs; [ coreutils ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ kmod systemd ];
          text = if pkgs.stdenv.hostPlatform.isLinux then ''
            set -euo pipefail
            rule=/etc/udev/rules.d/99-kanata-uinput.rules
            printf '%s\n' 'KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"' | sudo tee "$rule" >/dev/null
            sudo usermod -aG input "$USER"
            sudo modprobe uinput
            sudo udevadm control --reload-rules
            sudo udevadm trigger --subsystem-match=misc
            printf '%s\n' 'Kanata permissions installed. Log out and in once, then run: nix run .#switch-arch'
          '' else ''
            printf '%s\n' 'The Linux input bootstrap is only available on Linux.' >&2
            exit 1
          '';
        };
      };
    in {
      darwinConfigurations.macos-personal = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit self home-manager nixpkgs-opencode; };
        modules = [ ./hosts/macos-personal.nix ];
      };

      darwinConfigurations.macos-work = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit self home-manager nixpkgs-opencode; };
        modules = [ ./hosts/macos-work.nix ];
      };

      homeConfigurations."sly@arch-kde" = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs { system = "x86_64-linux"; config.allowUnfree = true; };
        extraSpecialArgs = { inherit self nixpkgs-opencode; };
        modules = [ ./hosts/arch-kde.nix ];
      };

      apps."aarch64-darwin" = let
        sys = forSystem "aarch64-darwin";
      in {
        switch-personal = {
          type = "app";
          program = lib.getExe sys.switchPersonal;
          meta.description = "Rebuild the personal macOS profile with nix-darwin";
        };
        switch-work = {
          type = "app";
          program = lib.getExe sys.switchWork;
          meta.description = "Rebuild the work macOS profile with nix-darwin";
        };
      };

      apps."x86_64-linux" = let
        sys = forSystem "x86_64-linux";
      in {
        switch-arch = {
          type = "app";
          program = lib.getExe sys.switchArch;
          meta.description = "Rebuild the Arch Linux home profile with Home Manager";
        };
        bootstrap = {
          type = "app";
          program = lib.getExe sys.bootstrap;
          meta.description = "Install Linux input permissions for Kanata";
        };
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixpkgs-fmt;
      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixpkgs-fmt;
    };
}
