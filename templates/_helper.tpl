{{- define "dockerconfigjson" -}}
{{- $b64Token := printf "%s:%s" .user .token | b64enc -}}
{{- $dockerConfigJson := printf "{ \"auths\": { \"https://ghcr.io\": { \"auth\": \"%s\" } } }" $b64Token | b64enc -}}
{{- $dockerConfigJson -}}
{{- end -}}