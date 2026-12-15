# Define the S3 bucket contract (`kix.contracts.experimental.s3Bucket`):
# one bucket on an S3-compatible store and a key that may use it, for a
# consumer that takes the `s3Bucket` dependency.
#
# A provider package (garage-bucket) calls `check`, which requires every
# field. A consumer validates its dependency with `assertions`, so a
# `kix.mkImport` standing for a bucket elsewhere publishes the required
# fields only.
{
  mkContract,
  credentialsField,
  ...
}:
let
  isNonEmptyString = v: builtins.isString v && v != "";

  fields = {
    url = {
      required = true;
      shape = "the S3 endpoint, http:// or https:// then host[:port], with no path";
      test = v: builtins.isString v && builtins.match "https?://[^/]+" v != null;
    };
    bucket = {
      required = true;
      shape = "the bucket name";
      test = isNonEmptyString;
    };
    region = {
      required = true;
      shape = "the region the store signs requests for, such as us-east-1";
      test = isNonEmptyString;
    };
    # Path-style addressing puts the bucket in the path (`<url>/<bucket>`).
    # A store reached by a Service name has no wildcard DNS for
    # `<bucket>.<host>`, so it needs path style.
    pathStyle = {
      required = false;
      shape = "true when clients must put the bucket in the path instead of the host name";
      test = builtins.isBool;
    };
    credentials = credentialsField {
      keys = [
        "accessKeyId"
        "secretAccessKey"
      ];
    };
  };
in
mkContract {
  name = "S3 bucket";
  alias = "s3Bucket";
  remedyNoun = "bucket";
  inherit fields;
}
