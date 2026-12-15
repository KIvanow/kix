+++
kind = "error"
library = ["kix.mkEnv", "kix.envRefs", "kix.envOrder", "kix.gatewayPathType"]
id = "K0603"
remove-in = "0.14"
+++
In custom packages, replace `kix.mkEnv attrs list` with `kix.mkEnvVars attrs ++ list`. Packages can no longer call `kix.mkEnv`, so cluster definitions are now the only place where `kix.mkEnv` is available, where it stamps instance sets into environments. Also remove any references in packages to `kix.envRefs`, `kix.envOrder`, and `kix.gatewayPathType`. These were internal helpers with no public replacement. Reading any of these four names in a package fails evaluation with `[K0603]`.
