{
  description = "custom Nix packages";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    opam-nix.url = "github:tweag/opam-nix";
  };

  outputs = inputs@{ flake-parts, nixpkgs, opam-nix, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      #systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      systems = [ "x86_64-linux" ];

      perSystem = { pkgs, self', ... }: {
        packages.sail = pkgs.callPackage ./pkgs/sail.nix {
	  inherit opam-nix;
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            cowsay
            lolcat
            self'.packages.sail
          ];
          GREETING = "custom packages collection devshell";
          shellHook = ''
            echo $GREETING | cowsay | lolcat
          '';
        };
      };
    };
}
