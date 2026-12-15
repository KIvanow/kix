+++
kind = "added"
packages = ["experimental/garage", "experimental/garage-bucket"]
library = ["kix.contracts.experimental.s3Bucket"]
+++
The experimental `garage` package runs Garage 2.6.0, an S3-compatible object store, as a StatefulSet of three pods by default, each object stored on all three; `replicas = 1` runs one pod with no copies. A Job assigns the cluster layout after the pods start, and again when `replicas` or the data volume's size changes, placing the copies in different zones of the Kubernetes nodes. The experimental `garage-bucket` package creates a bucket and imports one access key from a secret in the consumer's namespace, with read, write, and owner permissions and, on the one instance that writes the bucket, optional lifecycle expiry (`lifecycle.expireAfterDays`, `lifecycle.abortIncompleteUploadsAfterDays`). Its `out` follows the new experimental contract `kix.contracts.experimental.s3Bucket` (`url`, `bucket`, `region`, `pathStyle`, `credentials`), taken as the `s3Bucket` dependency.
