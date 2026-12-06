{ pkgs, self }:

pkgs.stdenv.mkDerivation {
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

    ln -s $out/bin/logicc $out/bin/logic
  '';

  meta = {
    description = "LogicC low-level language with native JIT.";
    mainProgram = "logic";
    platforms = pkgs.lib.platforms.unix;
  };
}