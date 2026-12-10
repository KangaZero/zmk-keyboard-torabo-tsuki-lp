{
  description = "torabo-tsuki LP ZMK config — flashing helper";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        # writeShellApplication adds `set -euo pipefail` and runs shellcheck at build time.
        flash = pkgs.writeShellApplication {
          name = "torabo-flash";
          runtimeInputs = [ pkgs.git ];
          # Default to the .uf2 files committed at this flake's revision, so
          # `nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left` works without a clone.
          text = ''
            export FIRMWARE_DIR_DEFAULT="${self}/firmware"
          ''
          + builtins.readFile ./scripts/flash.sh;
        };
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.flash;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.flash}/bin/torabo-flash";
          meta.description = "Flash torabo-tsuki LP firmware (left | right | reset | file.uf2)";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.flash
            pkgs.gh
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
