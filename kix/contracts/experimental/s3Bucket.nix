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
  endpoints,
  ...
}:
let
  isNonEmptyString = v: builtins.isString v && v != "";

  fields = {
    url = {
      required = true;
      shape = "an S3 endpoint base URL of the form http://host[:port] or https://host[:port], with a numeric port and no path, query, or fragment";
      # Consumers read the host and port with the same parser.
      test =
        v:
        builtins.isString v && builtins.match "https?://[^/?#]+" v != null && endpoints.parseUrl v != null;
    };
    bucket = {
      required = true;
      shape = "a non-empty bucket name string";
      test = isNonEmptyString;
    };
    region = {
      required = true;
      shape = "a non-empty S3 region string, such as us-east-1";
      test = isNonEmptyString;
    };
    # Path-style addressing puts the bucket in the path (`<url>/<bucket>`).
    # A store reached by a Service name has no wildcard DNS for
    # `<bucket>.<host>`, so it needs path style.
    pathStyle = {
      required = false;
      shape = "true or false for whether clients must put the bucket name in the URL path (<url>/<bucket>) instead of the hostname";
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
  remedyNoun = "S3 bucket";
  inherit fields;
}
