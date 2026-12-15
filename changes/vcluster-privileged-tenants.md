+++
kind = "added"
packages = ["experimental/vcluster"]
+++
A virtual cluster can now let its tenants run privileged pods, such as node agents, on the host's nodes. Set `config.podSecurity = "privileged"` on the `vcluster` instance and approve it with `approve.createdPods.privileged = true` on the same instance. The host namespace then enforces `privileged`. Without the approval, the build fails and names the line to add.
