{
  description = "Ix research paper, built reproducibly with Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system:
        f nixpkgs.legacyPackages.${system});

      # flake.lock retains the existing nixpkgs pin.
      texliveFor = pkgs: pkgs.texliveSmall.withPackages (ps: with ps; [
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
            latexmk -pdf -interaction=nonstopmode -halt-on-error ${main}.tex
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
          packages = [ (texliveFor pkgs) pkgs.jujutsu pkgs.poppler-utils ];
        };
      });
    };
}
