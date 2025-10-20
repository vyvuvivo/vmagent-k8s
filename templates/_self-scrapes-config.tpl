{{- define "self-scrapes.config" -}}
{{- if and (index .Values "global" "vmagent" "enabled") (index .Values "victoria-metrics-agent" "vmagentMonitor") -}}
# Scrape config for vmagent
- job_name: "victoria-metrics-agent"
  kubernetes_sd_configs:
    - role: pod
  relabel_configs:
    - source_labels: [__meta_kubernetes_pod_label_app_kubernetes_io_name]
      action: keep
      regex: victoria-metrics-agent
    - action: labelmap
      regex: __meta_kubernetes_pod_label_(.+)
{{- end -}}
{{- end }}