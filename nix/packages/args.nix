top @ {lib, ...}: let
  inherit (lib) optionals concatStringsSep toString;
  inherit (top.config) src;
in {
  perSystem = {
    config,
    pkgs,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) isDarwin;
    inherit
      (config)
      craneLib
      llvm
      ;

    cliCrate = craneLib.crateNameFromCargoToml {
      cargoToml = "${src}/clients/cli/Cargo.toml";
    };

    mkFlags = flags: concatStringsSep " " (map (x: "-C ${x}") flags);

    flags = [
      "linker=${llvm.clang}/bin/cc"
      "link-args=-fuse-ld=lld"
    ];

    CFLAGS = ["-O3 -pipe"];
    LDFLAGS = ["-fuse-ld=lld"];

    mkCommonArgs = args @ {flags, ...}:
      {
        src = craneLib.cleanCargoSource src;
        inherit (cliCrate) pname version;
        cargoExtraArgs = "--locked --package spl-token-cli";
        strictDeps = true;
        enableParallelBuilding = true;
        RUSTFLAGS = mkFlags flags;

        nativeBuildInputs =
          [
            pkgs.pkg-config
            pkgs.protobuf
            llvm.clang
            llvm.bintools
            config.bindgenHook
          ]
          ++ optionals isDarwin [
            pkgs.darwin.DarwinTools
          ];

        buildInputs =
          (with pkgs; [
            bzip2
            jemalloc
            libusb1
            openssl
            rocksdb
            zstd
          ])
          ++ [
            llvm.libcxx
          ];

        env = {
          CARGO_PROFILE_RELEASE_LTO = "thin";
          OPENSSL_NO_VENDOR = true;
          ROCKSDB_INCLUDE_DIR = "${pkgs.rocksdb}/include";
          ROCKSDB_LIB_DIR = "${pkgs.rocksdb}/lib";
          ZSTD_SYS_USE_PKG_CONFIG = true;
        };

        CFLAGS = toString CFLAGS;
        LDFLAGS = toString LDFLAGS;

        hardeningDisable = [
          "zerocallusedregs"
          "stackprotector"
          "libcxxhardeningfast"
          "strictoverflow"
        ];
      }
      // (builtins.removeAttrs args ["flags"]);
  in {
    options = {
      commonArgs = lib.mkOption {
        type = lib.types.attrs;
        internal = true;
      };
      commonArgsNative = lib.mkOption {
        type = lib.types.attrs;
        internal = true;
      };
    };
    config = {
      commonArgs = mkCommonArgs {
        flags = flags ++ optionals isDarwin ["target-cpu=apple-m1"];
        CFLAGS = CFLAGS ++ optionals isDarwin ["-mcpu=apple-m1"];
      };

      commonArgsNative = let
        inherit (top.config) native;
      in
        mkCommonArgs {
          NIX_ENFORCE_NO_NATIVE = 0;
          flags = flags ++ ["target-cpu=${native}"];
          CFLAGS = CFLAGS ++ ["-mcpu=${native}"];
        };
    };
  };
}
