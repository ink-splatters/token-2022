top @ {inputs, ...}: {
  perSystem = {
    config,
    pkgs,
    ...
  }: let
    inherit (config) craneLib commonArgsNative cargoArtifacts;
  in {
    checks = {
      inherit (config.packages) spl-token-cli;

      cargo-audit = craneLib.cargoAudit {
        inherit (top.config) src;
        inherit (inputs) advisory-db;
        inherit (commonArgsNative) pname version;
      };

      cargo-clippy = craneLib.cargoClippy (
        commonArgsNative
        // {
          inherit cargoArtifacts;
          cargoClippyExtraArgs = "-- --deny warnings";
        }
      );

      cargo-doc = craneLib.cargoDoc (
        commonArgsNative
        // {
          inherit cargoArtifacts;
        }
      );

      cargo-deny = craneLib.cargoDeny {
        inherit (top.config) src;
        inherit (commonArgsNative) pname version;
        cargoDenyChecks = "bans licenses sources";
      };

      cargo-fmt = craneLib.cargoFmt {
        inherit (top.config) src;
        inherit (commonArgsNative) pname version;
      };

      cargo-nextest = craneLib.cargoNextest (
        commonArgsNative
        // {
          inherit cargoArtifacts;
          partitions = 1;
          partitionType = "count";
          NEXTEST_PROFILE = "local";
        }
      );

      spl-token-cli-udeps = craneLib.mkCargoDerivation (
        let
          inherit (commonArgsNative) nativeBuildInputs;
        in
          builtins.removeAttrs commonArgsNative ["nativeBuildInputs"]
          // {
            inherit cargoArtifacts;
            pnameSuffix = "-udeps";
            buildPhaseCargoCommand = "cargo udeps --locked --package spl-token-cli";
            doInstallCargoArtifacts = false;
            nativeBuildInputs =
              nativeBuildInputs
              ++ [
                pkgs.cargo-udeps
              ];
          }
      );
    };
  };
}
