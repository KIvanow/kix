# Expose the `kix.run/*` annotation and label keys and their canonical
# values from `core/annotations.nix` (`kix.keys`, `kix.keyValues`).
{ lib }:

let
  inherit (import ../core/error.nix { inherit lib; }) fail;
  kixAnnotations = import ../core/annotations.nix;
  kixKeys = kixAnnotations.keys;
in
{
  # Expose annotation keys from `core/annotations.nix`.
  # `derived` refuses the removed key with its change record id.
  keys = kixKeys // {
    derived = fail {
      id = "K7220";
      message = "`kix.keys.derived` was removed because Kix no longer adds the `${kixAnnotations.key "derived"}` label to generated network policies. Kix stopped the build.";
      fix = "Remove `kix.keys.derived`. To read or set the `${kixKeys.policyType}` label key, use `kix.keys.policyType` instead (basic per-workload ingress and egress policies do not carry `${kixKeys.policyType}`).";
    };
  };

  # Expose canonical annotation values from `core/annotations.nix`.
  keyValues = kixAnnotations.values;
}
