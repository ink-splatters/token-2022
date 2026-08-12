{lib, ...}: {
  perSystem = {
    config,
    pkgs,
    ...
  }: {
    options = {
      llvm = lib.mkOption {
        type = lib.types.attrs;
        internal = true;
      };
      bindgenHook = lib.mkOption {
        type = lib.types.package;
        internal = true;
      };
    };
    config = {
      llvm = pkgs.llvmPackages_latest;

      bindgenHook = let
        inherit (pkgs.rustPlatform) bindgenHook;
      in
        bindgenHook.override {
          inherit (config.llvm) clang;
        };
    };
  };
}
