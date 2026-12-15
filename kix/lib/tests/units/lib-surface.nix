# Tests for `surface.nix`, which lists every name in the three sets called
# `kix`, and for the names packages can no longer read.
# Loaded by ../default.nix with the other files in this directory.

{
  lib,
  kixlib,
  publicKix,
  ...
}:

let
  surface = import ../../surface.nix { inherit lib; };
  helpers = import ../caught.nix { inherit lib; };
  caughtVocab = helpers.loadCaughtFull ../../vocab/default.nix { inherit lib; };

  # Return the id of the error reading `kix.<name>` raises in a package, or
  # null when reading it succeeds.
  refusalId =
    name:
    let
      r = caughtVocab.${name};
    in
    if builtins.isAttrs r && r ? thrown then
      (builtins.head (helpers.records r.thrown)).id or null
    else
      null;

  moduleOwn = {
    mkImport = "mkImport";
    interface = "interface";
  };
in
{
  lib-surface-package-refusals =
    map refusalId [
      "mkEnv"
      "envRefs"
      "envOrder"
      "gatewayPathType"
    ] == [
      "K0603"
      "K0603"
      "K0603"
      "K0603"
    ]
    || throw "kix.mkEnv, envRefs, envOrder, and gatewayPathType should refuse with K0603 in packages";

  # Cluster definitions keep their own `mkEnv`, and share `version` and
  # `image` with packages.
  lib-surface-cluster-set =
    builtins.isFunction publicKix.mkEnv
    && publicKix.version == kixlib.version
    && publicKix ? image
    && !(kixlib ? mkImport)
    && !(publicKix ? mergeEnv);

  lib-surface-module-set =
    builtins.attrNames (
      surface.select {
        audience = "modules";
        values = kixlib // moduleOwn;
        own = moduleOwn;
      }
    ) == [
      "interface"
      "mkImport"
      "version"
      "versionAtLeast"
      "versionAtMost"
      "versionOfTag"
    ];

  lib-surface-refuses-unlisted-names =
    !(builtins.tryEval (
      surface.select {
        audience = "packages";
        values = {
          notListed = 1;
        };
      }
    )).success;
}
