{
  description = "Ix research paper, built reproducibly with Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      toolchain = builtins.fromJSON (builtins.readFile ./tex-toolchain.json);
      texliveDatabase = (import (nixpkgs + "/pkgs/tools/typesetting/tex/texlive/tlpdb.nix"))."00texlive.config";
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system:
        f nixpkgs.legacyPackages.${system});

      # Historic CI images install the frozen upstream TeX Live snapshot.
      texliveFor = pkgs:
        assert nixpkgs.lib.assertMsg toolchain.texlive.frozen
          "tex-toolchain.json must select a frozen TeX Live release";
        assert nixpkgs.lib.assertMsg (texliveDatabase == toolchain.texlive)
          "The nixpkgs TeX Live snapshot does not match tex-toolchain.json: expected ${builtins.toJSON toolchain.texlive}, got ${builtins.toJSON texliveDatabase}. Select a matching nixpkgs revision in flake.lock.";
        pkgs.texliveSmall.withPackages (ps: with ps; [
          tufte-latex
          biblatex biber xargs url bookmark
          catchfile changepage fancyhdr geometry hardwrap hyperref ifmtarg
          natbib paralist placeins ragged2e sauerj setspace textcase titlesec
          units xcolor xifthen
          palatino mathpazo fpl helvetic bera
          booktabs fancyvrb microtype latexmk
        ]);

      mkDocument = pkgs: { pname, version, src, main }:
        pkgs.stdenvNoCC.mkDerivation {
          inherit pname version src;
          nativeBuildInputs = [ (texliveFor pkgs) ];
          FORCE_SOURCE_DATE = "1";

          buildPhase = ''
            runHook preBuild
            export TEXMFVAR="$TMPDIR/texmf-var"
            export TEXMFCONFIG="$TMPDIR/texmf-config"
            export TEXMFCACHE="$TMPDIR/texmf-cache"
            mkdir -p "$TEXMFVAR" "$TEXMFCONFIG" "$TEXMFCACHE"
            latexmk ${nixpkgs.lib.escapeShellArgs toolchain.latexmk.args} ${main}.tex
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm444 ${main}.pdf "$out/${main}.pdf"
            runHook postInstall
          '';
        };
    in
    {
      packages = forEachSystem (pkgs:
        let
          paper = mkDocument pkgs {
            pname = "ix-paper";
            version = "2026-09-05";
            main = "paper";
            src = nixpkgs.lib.fileset.toSource {
              root = ./.;
              fileset = nixpkgs.lib.fileset.unions [
                ./paper.tex ./figures ./references.bib
              ];
            };
          };
        in {
          inherit paper;
          default = paper;
        });

      checks = forEachSystem (pkgs: {
        inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) paper;
      });

      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            (texliveFor pkgs) pkgs.jujutsu pkgs.poppler-utils
            pkgs.lychee pkgs.typos pkgs.tex-fmt
          ];
        };
      });
    };
}
