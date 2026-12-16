+++
kind = "fixed"
+++
A pod volume with no source now stops the build with the always-on check `validation.volumeHasSource`. The Kubernetes API server rejects such a volume, so the deploy already failed. The check was the scorecard rule `reliability.volumeHasSource`, which only warned unless `scorecard.maxDefaultLevel` was `"error"`. A source whose fields are all `null` still counts as no source, so write a literal `{ }` for an intentionally empty source or wrap helper output in `kix.keep`. The check now also reads the volumes of CronJobs, Jobs, and Pods.

The scorecard rule `security.nonRoot` now uses the same test as the `runAsRoot` control of `podSecurity.approve`. A container whose `runAsUser` resolves to `0` is reported even when `runAsNonRoot = true`, which the kubelet refuses to start anyway. A container that sets a non-zero `runAsUser` passes even when `runAsNonRoot = false`.
