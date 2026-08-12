{
  description = "Sylvain's cross-platform workstation configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
    let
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
            ++ pkgs.lib.optionals pkgs.stdenv.isLinux [ kmod systemd ];
          text = if pkgs.stdenv.isLinux then ''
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
        specialArgs = { inherit self home-manager; };
        modules = [ ./hosts/macos-personal.nix ];
      };

      darwinConfigurations.macos-work = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit self home-manager; };
        modules = [ ./hosts/macos-work.nix ];
      };

      homeConfigurations."sly@arch-kde" = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs { system = "x86_64-linux"; config.allowUnfree = true; };
        extraSpecialArgs = { inherit self; };
        modules = [ ./hosts/arch-kde.nix ];
      };

      apps = builtins.mapAttrs
        (system: _: let apps = forSystem system; in {
          switch-personal = { type = "app"; program = "${apps.switchPersonal}/bin/dotfiles-switch-personal"; };
          switch-work = { type = "app"; program = "${apps.switchWork}/bin/dotfiles-switch-work"; };
          switch-arch = { type = "app"; program = "${apps.switchArch}/bin/dotfiles-switch-arch"; };
          bootstrap = { type = "app"; program = "${apps.bootstrap}/bin/dotfiles-bootstrap"; };
        })
        {
          aarch64-darwin = null;
          x86_64-linux = null;
        };
    };
}
