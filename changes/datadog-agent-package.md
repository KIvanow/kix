+++
kind = "added"
packages = ["experimental/datadog-operator", "experimental/datadog-agent"]
+++
New experimental packages `datadog-operator` and `datadog-agent` run the Datadog Agent through the Datadog Operator, the install method Datadog recommends, for clusters whose teams already use Datadog. `datadog-operator` runs Datadog Operator 1.32.0 for its own namespace. `datadog-agent` writes a DatadogAgent for Agent 7.86.1 there, takes the API key and the Cluster Agent token from the `apiKey` and `clusterAgentToken` secret dependencies, and needs `site` and `clusterName`. One instance serves the cluster under the `datadogAgent` alias. Logs, APM, and DogStatsD are off until turned on; the admission controller, remote configuration, orchestrator explorer, and service discovery are off. The package writes the network policies for the agents' pods.
