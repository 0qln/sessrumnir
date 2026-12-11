{
  description = "Sessrúmnir, my personal site";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux" "aarch64-linux"];
      perSystem = {pkgs, ...}: {
        packages = {
          # the static site, served as files by nginx
          site = pkgs.buildNpmPackage {
            pname = "sessrumnir-site";
            version = "0.0.1";
            src = ./web;
            npmDepsHash = "sha256-CHwM95qt89+UmgQCYxanfJBsfWWD2IXV89N0sw2mAGU=";
            installPhase = ''
              cp -r build $out
            '';
          };

          # the message-in-a-bottle backend
          ratatoskr = pkgs.rustPlatform.buildRustPackage {
            pname = "ratatoskr";
            version = "0.1.0";
            src = ./ratatoskr;
            cargoLock.lockFile = ./ratatoskr/Cargo.lock;
            meta.mainProgram = "ratatoskr";
          };
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            nodejs
            cargo
            rustc
            rust-analyzer
            rustfmt
            clippy
          ];
        };
      };
    };
}
