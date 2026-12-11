# Tarea 001: release de KakuBoard desde el fork personal

- **Estado**: diseño aprobado. Implementación no iniciada.
- **Repos**: `robert-flo/kaku-board` (fork personal) y `robert-flo/kaku-board-arch` (paquete Arch).
- **Decisiones**: [ADR 0001](../../adr/0001-modelo-de-ramas-y-remotes.md), [ADR 0002](../../adr/0002-esquema-de-tags-y-release.md).
- **Glosario**: [GLOSSARY.md](../../GLOSSARY.md).

## Contexto

`kaku-board` es un shadow fork de `kaku-app/kaku-board`. Hoy su rama local `master` sigue a `origin/master` (a60a7f8), el tag `v0.1.0` es heredado y el workflow `sync-upstream.yml` rebasea `master` sobre openboard a diario con `force-with-lease`. El fork remoto `robert-flo/kaku-board` todavía no existe.

`kaku-board-arch` empaqueta el tarball del tag estable de `kaku-app/kaku-board`: `PKGBUILD` con `pkgver=0.1.0`, `pkgrel=1`, `url` de kaku-app y sha256 `b5a2f7fb...`. Su test de contrato exige que `url` apunte a kaku-app, así que el cambio de pin obliga a actualizar el test.

## Objetivo

Que KakuBoard se libere desde `personal` y que `kaku-board-arch` instale ese release, sin depender de la rama ni de los tags de otro repositorio para la versión que usan las PCs personales.

## Decisiones

| Tema | Decisión |
|---|---|
| Ramas | `personal` default, `upstream` espejo fast-forward, cherry-pick manual |
| `master` | Se renombra a `personal`; se borra solo del fork, no de kaku-app |
| Identidad | Se conserva `2e2f9be` en la historia; el tag `v0.1.0` no se mueve |
| Remotes | `origin` = fork personal, `upstream` = kaku-app, `fo-upstream` se conserva |
| Primer tag | `v0.2.0`, anotado, firmado si hay clave |
| Makefile | Completo: `sync`, `report`, `build`, `test`, `store-snapshot`, `dev`, `install-check`, `release` |
| `sync` | Espejo upstream fast-forward y rebase de `personal` sobre `origin/personal`; nunca mezcla upstream |
| Workflow de sync | Se mantiene, pero solo actualiza el espejo `upstream`; no rebasea ni fuerza `personal` |
| `-arch` | Mismo spec, ticket bloqueado hasta el tag `v0.2.0` |

## Fuera de alcance

- Tocar `kaku-app/kaku-board`, abrir PRs hacia upstream, force push o mover tags existentes.
- Cambiar el pin de `kaku-board-arch` antes de que exista `v0.2.0`.
- Mergear PRs sin aprobación de Roberto.
- Implementar el release en esta sesión.

## Entregables

1. `GLOSSARY.md` y los ADRs 0001 y 0002 en `adr/` (el repo ignora `/docs/`).
2. Este spec padre.
3. [Ticket 001: fork personal y release](tickets/001-fork-personal-y-release.md).
4. [Ticket 002: pin del paquete Arch](tickets/002-arch-pin-al-fork.md), bloqueado.

## Criterios de aceptación

- `personal` es la rama por defecto de `robert-flo/kaku-board` y `master` ya no existe en el fork.
- El espejo `upstream` se actualiza fast-forward y `personal` solo se mueve por cherry-pick o por rebase local sobre su propio remoto.
- `make release` crea `v0.2.0` anotado sobre `personal` y lo publica.
- `kaku-board-arch` apunta al tag `v0.2.0` del fork, con sha256 verificado, tests y CI en verde, y PR aprobado.

## Riesgos

- El fork no existe todavía; crearlo es el primer paso de implementación.
- `sync-upstream.yml` hoy fuerza `master`; si no se reescribe antes del rename, puede recrear o pisar ramas.
- `ci.yml` dispara en `main`, así que no correrá sobre `personal` hasta que se cambie el trigger (igual que `pages.yml`).
- Si se mueve un tag, el sha256 del paquete deja de coincidir.
