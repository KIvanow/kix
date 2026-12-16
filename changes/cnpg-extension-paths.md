+++
kind = "added"
packages = ["cnpg-cluster"]
+++
Each `extensions` entry on `cnpg-cluster` accepts CloudNativePG's `extension_control_path`, `dynamic_library_path`, `ld_library_path`, `bin_path`, and `env`, and passes them to the Cluster unchanged, for images that keep their files outside CloudNativePG's default folders or need extra shared libraries.
