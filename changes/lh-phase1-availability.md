+++
kind = "fixed"
library = ["deps.<name>.config"]
+++
A `deps.<name>.config` function now reads the consumer's config at the consumer's availability level and with the cluster's `defaultLimits`. Before, it read option defaults as if the availability level were `none`, so a value such as `replicas` could differ from the value the consumer deployed with.
