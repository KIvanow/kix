# Define the contract for a package that runs a Kubernetes cluster inside
# the host cluster and publishes how to reach it on `root.out`
# (`kix.contracts.experimental.cluster`). The `vcluster` package provides
# it, one instance per virtual cluster. No package reads it yet. The facts
# are for the flavor of a cluster definition that deploys into the inner
# cluster.
#
# The kubeconfig in `credentials` carries the cluster's CA, so the contract
# has no separate CA field. Kix's readiness of the provider's workloads
# covers whether the cluster accepts requests, so it has no readiness field
# either.
{
  lib,
  mkContract,
  credentialsField,
  ...
}:
let
  isString = builtins.isString;
  isPort = v: builtins.isInt v && v > 0 && v < 65536;

  # What the inner definition's flavor reads. A provider sets every field,
  # so a flavor never guesses a default.
  factFields = {
    storageClassSync = builtins.isBool;
    networkPolicySync = builtins.isBool;
    podSecurity =
      v:
      builtins.elem v [
        "privileged"
        "baseline"
        "restricted"
      ];
    dns = v: builtins.isAttrs v && builtins.isAttrs (v.podLabels or null) && isPort (v.port or null);
    apiServerPort = isPort;
  };

  fields = {
    endpoint = {
      shape = "an https:// URL of the API server inside the host cluster";
      test = v: isString v && lib.hasPrefix "https://" v;
    };
    # The kubeconfig the provider writes for an administrator of the inner
    # cluster, with its CA.
    credentials = credentialsField { keys = [ "config" ]; };
    facts = {
      shape = "{ storageClassSync; networkPolicySync; podSecurity; dns = { podLabels; port; }; apiServerPort; } with booleans, a Pod Security level, a label set, and port numbers";
      test =
        v:
        builtins.isAttrs v
        && lib.all (f: v ? ${f} && factFields.${f} v.${f}) (builtins.attrNames factFields);
    };
  };
in
mkContract {
  name = "cluster";
  alias = "cluster";
  remedyNoun = "cluster provider";
  inherit fields;
}
