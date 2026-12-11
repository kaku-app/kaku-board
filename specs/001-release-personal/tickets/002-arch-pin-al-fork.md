# Ticket 002: pin del paquete Arch al fork personal

- **Repo**: `robert-flo/kaku-board-arch`
- **Bloqueado por**: ticket 001 y el tag `v0.2.0` de `robert-flo/kaku-board`.
- **Estado**: no implementar hasta que el tag exista.

## Objetivo

Que `kaku-board-arch` compile e instale el tarball de `v0.2.0` del fork personal, con sha256 verificado y sin referencias a `kaku-app/kaku-board` en la fuente del paquete.

## Pasos

1. Calcular el sha256 del tarball `https://github.com/robert-flo/kaku-board/archive/refs/tags/v0.2.0.tar.gz`.
2. En `paquete.yml`, cambiar `fuente` a `robert-flo/kaku-board`; conservar `canal: stable`.
3. En `PKGBUILD`: `pkgver=0.2.0`, `pkgrel=1`, `url` del fork, `source` con el tag `v0.2.0` y el sha256 nuevo.
4. Regenerar `.SRCINFO` con `makepkg --printsrcinfo`.
5. Actualizar `tests/test-contrato-empaquetado.sh`: la aserción de `url` debe exigir el fork, no kaku-app.
6. Actualizar `README.md` y `AGENTS.md` donde mencionen `kaku-app/kaku-board`.
7. Correr `./pa check`, `bash tests/test-contrato-empaquetado.sh` y `makepkg --cleanbuild --force`.
8. Abrir PR a `main` con squash, identidad `Roberto Flores <25asab015@ujmd.edu.sv>`, sin trailers de agentes, y esperar aprobación.

## Criterios de aceptación

- `PKGBUILD` y `.SRCINFO` coinciden en `pkgver=0.2.0`, `pkgrel=1`, `url` del fork y sha256.
- El test de contrato valida el fork y falla si alguien vuelve a pinchar kaku-app.
- `./pa check` y el CI quedan verdes.
- El paquete construido instala binario, `.desktop`, íconos y licencias.
- PR aprobado por Roberto antes de mergear.

## Notas

- El `pkgrel` actual es 1, no 3 como decía el enunciado.
- No cambiar el pin antes de que `v0.2.0` exista.
