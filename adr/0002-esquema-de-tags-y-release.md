# Esquema de tags y release

`v0.1.0` ya está tomado por la historia heredada de upstream, así que el primer tag propio se crea desde `personal` como `v0.2.0`. Los tags son anotados y se firman solo si hay una clave GPG configurada. Un tag publicado nunca se mueve ni se reutiliza: si un release sale mal, se crea el siguiente. El paquete `kaku-board-arch` solo puede cambiar su pin después de que el tag exista y su tarball tenga sha256 calculado; hasta entonces su ticket queda bloqueado.

## Considered Options

- `v0.1.1`: se descartó porque el cambio no es solo de empaquetado, cambia la identidad y la línea de release.
- `v0.2.0-personal`: se descartó porque agrega un sufijo que complica la comparación semántica y el empaquetado.
- Tag lightweight: se descartó porque no deja mensaje ni fecha de release y no se puede firmar.

## Consequences

- `make release` debe exigir árbol limpio, correr los tests y crear el tag anotado.
- El sha256 del paquete Arch se calcula desde el tarball del tag, nunca desde una rama móvil.
