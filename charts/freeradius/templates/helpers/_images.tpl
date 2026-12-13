{{- /*
(c) 2026 Firmansyah Nainggolan <firmansyah@nainggolan.id>. All Rights Reserved.
SPDX-License-Identifier: APACHE-2.0
*/}}

{{/*
Image used by the `db-bootstrap` init container. The per-dialect defaults
live HERE (not in values.yaml) — each dialect maps to a canonical client
image that actually ships the matching CLI (`mysql` for mariadb,
`psql` for postgresql). User overrides via `bootstrap.database.image.*`
fill in field-by-field: any non-empty user value wins, anything empty
falls back to the dialect default. Sqlite never reaches this helper — the
Deployment only renders the `db-bootstrap` init container when the dialect is
`mysql` or `postgresql`.

To add a new dialect, extend `$defaults` below AND the SQL backend
validator's allowed-dialect list.
*/}}
{{- define "freeradius.bootstrap.database.image" -}}
{{- $defaults := dict
    "mysql"      (dict "registry" "docker.io" "repository" "bitnamilegacy/mariadb"    "tag" "11.4.7-debian-12-r2")
    "postgresql" (dict "registry" "docker.io" "repository" "bitnamilegacy/postgresql" "tag" "17.6.0-debian-12-r4")
-}}
{{- $default := index $defaults .Values.modules.sql.dialect | default dict -}}
{{- $user := .Values.bootstrap.database.image -}}
{{- $img := dict
    "registry"    (default (get $default "registry")   $user.registry)
    "repository"  (default (get $default "repository") $user.repository)
    "tag"         (default (get $default "tag")        $user.tag)
    "digest"      $user.digest
    "pullPolicy"  $user.pullPolicy
    "pullSecrets" $user.pullSecrets
-}}
{{ include "st-common.images.image" (dict "imageRoot" $img "global" .Values.global) }}
{{- end -}}

{{- define "freeradius.image.pullSecrets" -}}
  {{- include "st-common.images.pullSecrets" (dict "images" (list .Values.image .Values.bootstrap.volumePermissions.image .Values.metrics.image .Values.bootstrap.database.image) "global" .Values.global) -}}
{{- end -}}
