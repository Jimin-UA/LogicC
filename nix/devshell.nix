{ pkgs }:

pkgs.mkShell {
  packages = [
    pkgs.sbcl
  ];
}