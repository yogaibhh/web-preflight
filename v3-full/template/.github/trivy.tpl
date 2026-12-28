{{- range . }}{{ $target := .Target }}
{{- range .Vulnerabilities }}
{{ .Severity }} {{ .PkgName }} {{ .InstalledVersion }}, fixed in {{ if .FixedVersion }}{{ .FixedVersion }}{{ else }}no version yet{{ end }}: {{ .VulnerabilityID }} {{ .Title }}
{{- end }}
{{- range .Misconfigurations }}
{{ .Severity }} {{ $target }}: {{ .ID }} {{ .Title }}
{{- end }}
{{- end }}
