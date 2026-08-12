{
  lib,
  inputs,
  ...
}: {
  perSystem = {
    inputs',
    config,
    pkgs,
    ...
  }: {
    options = {
      mkCraneLib = lib.mkOption {
        type = lib.types.functionTo lib.types.attrs;
        internal = true;
        readOnly = true;
      };
      craneLib = lib.mkOption {
        type = lib.types.attrs;
        internal = true;
      };
    };
    config = {
      mkCraneLib = {
        toolchain,
        stdenv,
      }: let
        craneLib = (inputs.crane.mkLib pkgs).overrideToolchain toolchain;
      in
        craneLib.overrideScope (_: _: {
          stdenvSelector = _: stdenv;
        });
      craneLib = config.mkCraneLib {
        inherit (inputs'.fenix.packages.minimal) toolchain;
        inherit (config.llvm) stdenv;
      };
    };
  };
}
