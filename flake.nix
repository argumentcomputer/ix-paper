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
        pgf
      ]);
    in
    {
      packages = forEachSystem (pkgs:
        let
          paper = pkgs.stdenvNoCC.mkDerivation {
            pname = "ix-paper";
            version = "0.5.0-draft";
            src = nixpkgs.lib.fileset.toSource {
              root = ./.;
              fileset = nixpkgs.lib.fileset.unions [
                ./paper.tex
                ./references.bib
                ./figures
                ./data
                ./scripts/gen_paper_assets.py
              ];
            };
            nativeBuildInputs = [ (texliveFor pkgs) pkgs.python3 ];
            FORCE_SOURCE_DATE = "1";

            buildPhase = ''
              runHook preBuild
              export TEXMFVAR="$TMPDIR/texmf-var"
              export TEXMFCONFIG="$TMPDIR/texmf-config"
              export TEXMFCACHE="$TMPDIR/texmf-cache"
              mkdir -p "$TEXMFVAR" "$TEXMFCONFIG" "$TEXMFCACHE"
              python3 scripts/gen_paper_assets.py --check
              python3 scripts/gen_paper_assets.py --out-dir generated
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
          inherit paper;
          default = paper;
        });

      checks = forEachSystem (pkgs: {
        inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) paper;
      });

      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [ (texliveFor pkgs) pkgs.python3 pkgs.jujutsu pkgs.poppler-utils ];
        };
      });
    };
}
