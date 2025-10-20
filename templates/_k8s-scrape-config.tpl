{{/*
Kubernetes API Server Scrape Configuration Template
*/}}
{{- define "k8s-scrape.config" -}}
{{/* Monitor k8s from kube-state-metrics */}}
{{- if index .Values "global" "kubeStateMetrics" "enabled" -}}
# Scrape config for kube-state-metrics
- job_name: "kube-state-metrics"
  kubernetes_sd_configs:
    - role: endpointslice
  relabel_configs:
    - source_labels: [__meta_kubernetes_service_label_app_kubernetes_io_name]
      action: keep
      regex: kube-state-metrics
    - action: labelmap
      regex: __meta_kubernetes_pod_label_(.+)
{{- end -}}

{{/* Monitor k8s from node-exporter */}}
{{- if index .Values "global" "nodeExporter" "enabled" }}
# Scrape config for prometheus-node-exporter
- job_name: "prometheus-node-exporter"
  kubernetes_sd_configs:
    - role: endpointslice
  relabel_configs:
    - source_labels: [__meta_kubernetes_service_label_app_kubernetes_io_name]
      action: keep
      regex: prometheus-node-exporter
    - action: labelmap
      regex: __meta_kubernetes_pod_label_(.+)
{{- end -}}

{{/* Monitor k8s from cadvisor */}}
{{- if or (and (index .Values "global" "vmagent" "enabled") (index .Values "victoria-metrics-agent" "monitorKubernetes")) (index .Values "global" "prometheus" "enabled") }}
# Scrape config for Kubernetes API servers.
- job_name: 'kubernetes-apiservers'
  kubernetes_sd_configs:
    - role: endpointslice
  scheme: https
  tls_config:
    ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearer_token_file: /var/run/secrets/kubernetes.io/serviceaccount/token
  relabel_configs:
    - source_labels: [__meta_kubernetes_namespace, __meta_kubernetes_service_name, __meta_kubernetes_endpointslice_port_name]
      action: keep
      regex: default;kubernetes;https
# Scrape config for nodes (kubelet).
- job_name: 'kubernetes-nodes'
  kubernetes_sd_configs:
    - role: node
  scheme: https
  tls_config:
    ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearer_token_file: /var/run/secrets/kubernetes.io/serviceaccount/token
  relabel_configs:
    - action: labelmap
      regex: __meta_kubernetes_node_label_(.+)
    - target_label: __address__
      replacement: kubernetes.default.svc:443
    - source_labels: [__meta_kubernetes_node_name]
      regex: (.+)
      target_label: __metrics_path__
      replacement: /api/v1/nodes/${1}/proxy/metrics
# Scrape config for Kubelet cAdvisor.
- job_name: 'kubernetes-node-cadvisor'
  kubernetes_sd_configs:
    - role: node
  scheme: https
  tls_config:
    ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearer_token_file: /var/run/secrets/kubernetes.io/serviceaccount/token
  relabel_configs:
    - action: labelmap
      regex: __meta_kubernetes_node_label_(.+)
    - target_label: __address__
      replacement: kubernetes.default.svc:443
    - source_labels: [__meta_kubernetes_node_name]
      regex: (.+)
      target_label: __metrics_path__
      replacement: /api/v1/nodes/${1}/proxy/metrics/cadvisor
{{- end -}}
{{- end }}