# KakuBoard: release desde el fork personal

Lenguaje del proyecto para separar la línea propia de KakuBoard de la línea de upstream y de la del paquete Arch que la consume.

## Language

**Shadow fork**:
Fork de un proyecto ajeno que se mantiene sincronizado con su origen pero agrega cambios propios.
_Avoid_: fork espejo, clon, copia

**Fork personal**:
El repositorio `robert-flo/kaku-board`, donde `personal` es la rama por defecto y la fuente de todo release propio.
_Avoid_: fork propio, mi repo

**Rama personal**:
La rama `personal`, que contiene la historia propia de KakuBoard y de la que se crean los tags de release.
_Avoid_: master, main, rama de trabajo

**Espejo upstream**:
La rama `upstream`, copia fast-forward de `kaku-app/kaku-board`, usada solo como referencia para comparar y hacer cherry-picks.
_Avoid_: origin, upstream remoto, rama base

**Cherry-pick manual**:
Traer un commit puntual desde openboard o desde el espejo upstream a `personal`, decidido por una persona y no por un merge automático.
_Avoid_: auto-merge, rebase automático, sync automático

**Release tag**:
Tag anotado sobre `personal` que identifica una versión publicada y habilita el empaquetado.
_Avoid_: tag de upstream, versión heredada

**Pin**:
La versión y el sha256 exactos que el paquete Arch declara como fuente.
_Avoid_: última versión, versión flotante

**Canal stable**:
El canal de publicación de paquetes Arch del que se instala la versión estable.
_Avoid_: repo personal, canal de pruebas

**Store**:
La base SQLite donde KakuBoard guarda los datos del tablero.
_Avoid_: base de datos de la app, DB

**Snapshot**:
Copia atómica y consistente del store en un momento dado, para respaldo o pruebas.
_Avoid_: backup, dump

**Paquete hijo (-arch)**:
El repositorio `kaku-board-arch`, que empaqueta para Arch el tarball de un release tag.
_Avoid_: paquete Arch, PKGBUILD

**Ticket bloqueado**:
Ticket que no puede implementarse hasta que otro entregable exista, en este caso hasta el primer release tag de `personal`.
_Avoid_: ticket pendiente, ticket en espera
