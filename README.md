# obs-lab — Kubernetes Observability & Alerting Lab

3-node Kind cluster (`obs-lab`) on WSL2 running `kube-prometheus-stack` (Prometheus, Grafana, Alertmanager), custom `ServiceMonitor` and `PrometheusRule` CRDs, and an `ImagePullBackOff` failure simulation.

## Repository Structure
- `terraform/` — Kind cluster and Helm `kube-prometheus-stack` definitions (`providers.tf`, `main.tf`)
- `manifests/` — `kind-config.yaml`, `values-prom.yaml`, `demo-app.yaml`, `servicemonitor-demo.yaml`, `prometheusrule-sre.yaml`
- `screenshots/` — Evidence captures from the failure simulation and alerting UIs

## Quick Start
1. Provision cluster and monitoring stack:
   `terraform -chdir=terraform init && terraform -chdir=terraform apply`
2. Apply workload and CRD manifests:
   `kubectl apply -f manifests/demo-app.yaml`
   `kubectl apply -f manifests/servicemonitor-demo.yaml`
   `kubectl apply -f manifests/prometheusrule-sre.yaml`
3. Port-forward UIs (separate terminals):
   `kubectl port-forward -n monitoring svc/kube-prometheus-kube-prome-prometheus 9090:9090`
   `kubectl port-forward -n monitoring svc/kube-prometheus-kube-prome-alertmanager 9093:9093`
   `kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80`

## Incident Simulation: ImagePullBackOff
1. **Trigger:** Updated `deployment/web-demo` in `demo-app` to `nginx:does-not-exist`.
2. **Observation:** The new ReplicaSet pod entered `ErrImagePull` / `ImagePullBackOff` while the two existing `1/1` pods remained `Running` during the rolling update.
3. **Alerting:** Alertmanager (`localhost:9093/#/alerts`) grouped **2 alerts** under `namespace="demo-app"` (`DemoPodNotReady` and `DemoDeploymentReplicasMismatch`).
4. **Recovery:** Rolled back to `nginx:1.27-alpine` and verified pods returned to `1/1` Ready and alerts cleared.

## Evidence
- `screenshots/kubectl-imagepullbackoff.png` — Pod rollout & `ImagePullBackOff` state
- `screenshots/alertmanager-demo-app-alerts.png` — Alertmanager `demo-app` alert group
- `screenshots/prometheus-or-grafana.png` — Prometheus query/rules or Grafana view
