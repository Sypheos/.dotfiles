{
  description = "Sylvain's cross-platform workstation configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    albedo.url = "git+https://tangled.org/okami.mom/albedo";
    albedo.inputs.nixpkgs.follows = "nixpkgs";
    albedo.inputs.home-manager.follows = "home-manager";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, ... }:
    let
      inherit (nixpkgs) lib;

      forSystem = system: let
        pkgs = nixpkgs.legacyPackages.${system};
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

        switchNixos = pkgs.writeShellApplication {
          name = "dotfiles-switch-nixos";
          runtimeInputs = with pkgs; [ nixos-rebuild ];
          text = ''
            if [[ $(id -u) -ne 0 ]]; then
              exec sudo nixos-rebuild switch --flake ${self}#AuroraLinux "$@"
            fi
            exec nixos-rebuild switch --flake ${self}#AuroraLinux "$@"
          '';
        };

        testVm = pkgs.writeShellApplication {
          name = "dotfiles-test-vm";
          runtimeInputs = with pkgs; [ coreutils ];
          text = ''
            vm_dir="/tmp/aurora-vm-$(id -u)"
            mkdir -p "$vm_dir"
            export NIX_DISK_IMAGE="$vm_dir/AuroraLinux.qcow2"
            if [[ "''${1:-}" == "--reset" ]]; then
              shift
              rm -f "$NIX_DISK_IMAGE"
            fi
            export __EGL_VENDOR_LIBRARY_DIRS="${pkgs.mesa}/share/glvnd/egl_vendor.d"
            export LIBGL_DRIVERS_PATH="${pkgs.mesa}/lib/dri"
            export GBM_BACKENDS_PATH="${pkgs.mesa}/lib/gbm"
            export LD_LIBRARY_PATH="${lib.makeLibraryPath [ pkgs.mesa pkgs.libglvnd ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            printf 'Starting AuroraLinux VM (login: sly / password: sly)...\n'
            exec ${self.nixosConfigurations.AuroraLinux.config.system.build.vm}/bin/run-AuroraLinux-vm "$@"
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

      nixosConfigurations = rec {
        AuroraLinux = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit self home-manager; };
          modules = [ ./hosts/nixos-personal.nix ];
        };
        nixos-personal = AuroraLinux;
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
        switch-nixos = {
          type = "app";
          program = lib.getExe sys.switchNixos;
          meta.description = "Rebuild the NixOS workstation profile (AuroraLinux)";
        };
        test-vm = {
          type = "app";
          program = lib.getExe sys.testVm;
          meta.description = "Boot the AuroraLinux NixOS + Noctalia profile in a QEMU VM";
        };
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixpkgs-fmt;
      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixpkgs-fmt;
    };
}
