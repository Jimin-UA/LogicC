
{
  description = "LogicC - a experimental low-level interpreted language written in Common Lisp (SBCL).";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };

      app = pkgs.stdenv.mkDerivation {
        pname = "logicc";
        version = "1.0";

        src = self;

        nativeBuildInputs = [
          pkgs.makeWrapper
        ];

        dontBuild = true;

        installPhase = ''
          mkdir -p $out/share/logicc
          mkdir -p $out/bin

          cp -r src/. $out/share/logicc

          makeWrapper ${pkgs.sbcl}/bin/sbcl \
            $out/bin/logicc \
            --add-flags "--script $out/share/logicc/logicc.lisp"
        '';

        meta = {
          description = "LogicC low-level interpreted language.";
          mainProgram = "logicc";
          platforms = pkgs.lib.platforms.linux;
        };
      };

    in {
      packages.${system}.default = app;

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.sbcl
        ];
      };
    };
}
