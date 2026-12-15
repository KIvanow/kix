+++
kind = "error"
id = "K2286"
library = ["scope.mkCRD", "scope.mkCRDRef", "kix.mkImport"]
remove-in = "0.14"
+++
Set `holdsData` on a CRD declaration whose API group ends in `.k8s.io` but is not served by Kubernetes itself, such as `objectstorage.k8s.io`, `groupsnapshot.storage.k8s.io`, or `policy.networking.k8s.io`. Kix used to count every `*.k8s.io` group as built in, so it accepted these declarations without `holdsData` and treated their objects as holding no data. Kix now lists the built-in groups in `kix/lib/core/api-groups.json` and stops the build with `[K2286]` when such a declaration omits `holdsData`. Gateway API (`gateway.networking.k8s.io`) and volume snapshots (`snapshot.storage.k8s.io`) work as before. A CRD serves both, but Kix knows their kinds and still refuses `holdsData` for them.
