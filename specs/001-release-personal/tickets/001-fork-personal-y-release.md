# Ticket 001: fork personal y primer release

- **Repo**: `robert-flo/kaku-board`
- **Depende de**: nada.
- **Bloquea a**: ticket 002 del paquete Arch.

## Objetivo

Convertir el shadow fork en un fork personal con `personal` como default, espejo `upstream`, Makefile completo y el release `v0.2.0`.

## Pasos

1. Crear el fork real de `kaku-app/kaku-board` en `robert-flo/kaku-board` (`gh repo fork ... --remote=false`).
2. En el clon local: renombrar `origin` a `upstream`, agregar `origin` = `robert-flo/kaku-board` y conservar `fo-upstream`.
3. Renombrar la rama local `master` a `personal`, pushearla y configurarla como default del fork.
4. Borrar `master` del fork personal, nunca del repositorio de kaku-app. El tag `v0.1.0` no se toca.
5. Reescribir `sync-upstream.yml` para que solo actualice el espejo `upstream` fast-forward, sin rebase ni force push de `personal`.
6. Cambiar el trigger de `ci.yml` y `pages.yml` de `main` a `personal`.
7. Crear el `Makefile` con:
   - `sync`: fetch, `upstream` fast-forward y rebase de `personal` sobre `origin/personal`; aborta en conflicto y no pushea.
   - `report`: ahead/behind contra `upstream` y `origin`, último tag, cherry-picks pendientes y estado del árbol.
   - `build`: `cargo build --release --locked` en `linux/`.
   - `test`: `cargo test --locked` en `linux/`.
   - `store-snapshot`: `.backup` atómico de `STORE` (default `/z/kaku-board/OpenBoard.sqlite`) a `snapshots/`.
   - `dev`: `cargo run` con store de desarrollo aparte, sin tocar producción.
   - `install-check`: instala a un `DESTDIR` temporal y verifica binario, `.desktop`, íconos y licencias.
   - `release`: exige árbol limpio, corre `test`, crea tag anotado (firmado si hay clave) y lo publica.
8. Correr `make release TAG=v0.2.0`.

## Criterios de aceptación

- `personal` es default y `master` no existe en el fork.
- `upstream` es espejo fast-forward y `personal` no se rebasea automáticamente sobre upstream.
- `make help` lista los ocho targets y cada uno hace lo acordado.
- Existe `v0.2.0` anotado sobre `personal`, publicado en el fork, con `v0.1.0` intacto.

## Prohibido

- Force push, mover tags, tocar `kaku-app/kaku-board`, mergear sin aprobación.
