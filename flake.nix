{
  description = "kevin, a Markdown task runner";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        kevin = pkgs.stdenv.mkDerivation {
          pname = "kevin";
          version = "0.5.0"; # x-release-please-version
          src = self;
          nativeBuildInputs = [ pkgs.zig_0_17.hook ];
          meta = {
            description = "Markdown task runner";
            homepage = "https://github.com/mtxr/kevin";
            mainProgram = "kevin";
            platforms = systems;
          };
        };
        default = kevin;
      });

      apps = forAllSystems (pkgs: rec {
        kevin = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.kevin}/bin/kevin";
        };
        default = kevin;
      });
    };
}
