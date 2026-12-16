{
  description = "Ix research paper, built reproducibly with Lean 4 and Nix";

  nixConfig = {
    extra-substituters = [
      "https://argumentcomputer.cachix.org"
    ];
    extra-trusted-public-keys = [
      "argumentcomputer.cachix.org-1:ovhbTx1V56BYDerOWInQvXKXl68LlhNwEA+n7EWk1m4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    lean4-nix.url = "github:argumentcomputer/lean4-nix";
  };

  outputs = { self, nixpkgs, lean4-nix }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system:
        f {
          inherit system;
          pkgs = nixpkgs.legacyPackages.${system};
        });

      # flake.lock retains the existing nixpkgs pin for TeX Live caching.
      texliveFor = pkgs: pkgs.texliveSmall.withPackages (ps: with ps; [
        tufte-latex
        biblatex biber xargs url bookmark
        catchfile changepage fancyhdr geometry hardwrap hyperref ifmtarg
        natbib paralist placeins ragged2e sauerj setspace textcase titlesec
        units xcolor xifthen
        palatino mathpazo fpl helvetic bera
        booktabs fancyvrb microtype latexmk
        pgf
      ]);
    in
    {
      packages = forEachSystem ({ system, pkgs }:
        let
          lean = lean4-nix.lib.${system}.fromToolchainFile ./lean-toolchain;

          tools = pkgs.stdenv.mkDerivation {
            pname = "ix-paper-tools";
            version = "0.5.0";
            src = nixpkgs.lib.fileset.toSource {
              root = ./.;
              fileset = nixpkgs.lib.fileset.unions [
                ./lean-toolchain
                ./lakefile.toml
                ./IxPaper.lean
                ./IxPaper
                ./scripts
              ];
            };
            nativeBuildInputs = [ lean ];

            buildPhase = ''
              runHook preBuild
              export HOME="$TMPDIR"
              lake build gen-paper-assets check-paper-guards
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              install -Dm755 .lake/build/bin/gen-paper-assets "$out/bin/gen-paper-assets"
              install -Dm755 .lake/build/bin/check-paper-guards "$out/bin/check-paper-guards"
              runHook postInstall
            '';
          };

          paper = pkgs.stdenvNoCC.mkDerivation {
            pname = "ix-paper";
            version = "0.5.0-draft";
            src = nixpkgs.lib.fileset.toSource {
              root = ./.;
              fileset = nixpkgs.lib.fileset.unions [
                ./paper.tex
                ./references.bib
                ./figures
              ];
            };
            nativeBuildInputs = [ (texliveFor pkgs) tools ];
            FORCE_SOURCE_DATE = "1";

            buildPhase = ''
              runHook preBuild
              export TEXMFVAR="$TMPDIR/texmf-var"
              export TEXMFCONFIG="$TMPDIR/texmf-config"
              export TEXMFCACHE="$TMPDIR/texmf-cache"
              mkdir -p "$TEXMFVAR" "$TEXMFCONFIG" "$TEXMFCACHE"
              gen-paper-assets --check
              gen-paper-assets --out-dir generated
              latexmk -pdf -interaction=nonstopmode -halt-on-error paper.tex
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              install -Dm444 paper.pdf "$out/paper.pdf"
              runHook postInstall
            '';
          };
        in {
          inherit paper tools;
          default = paper;
        });

      checks = forEachSystem ({ system, ... }: {
        inherit (self.packages.${system}) paper tools;
      });

      devShells = forEachSystem ({ system, pkgs }:
        let
          lean = lean4-nix.lib.${system}.fromToolchainFile ./lean-toolchain;
        in {
          default = pkgs.mkShell {
            packages = [ (texliveFor pkgs) lean pkgs.stdenv.cc pkgs.jujutsu pkgs.poppler-utils ];
          };
        });
    };
}
