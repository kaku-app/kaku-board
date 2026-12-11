# Modelo de ramas y remotes del fork personal

KakuBoard nació como shadow fork de `kaku-app/kaku-board` con `master` como rama por defecto y un workflow que rebaseaba `master` sobre openboard a diario. Decidimos que `personal` sea la rama por defecto de `robert-flo/kaku-board`, que `upstream` sea un espejo fast-forward de `kaku-app/kaku-board`, y que los cambios de openboard o de upstream entren solo por cherry-pick manual. El fork real mantiene `origin` apuntando al fork personal y `upstream` al repositorio de kaku-app; `fo-upstream` queda como referencia de lectura para cherry-picks. Una vez que `personal` sea la default y esté publicada, `master` se borra del fork, nunca del repositorio de kaku-app. El tag heredado `v0.1.0` no se mueve.

## Considered Options

- Mantener `master` como default y agregar `personal` al lado: se descartó porque deja dos líneas igual de válidas y confunde qué rama se instala.
- Rebase automático de `personal` sobre upstream: se descartó porque impide elegir qué cambios propios entran y fuerza la rama.
- Renombrar `master` a `personal`: se eligió porque conserva la historia, el commit de identidad `2e2f9be` y el tag `v0.1.0` sin reescribir nada.

## Consequences

- El workflow `sync-upstream.yml` deja de tocar `personal`; solo actualiza el espejo `upstream`.
- `ci.yml` debe disparar sobre `personal`, no sobre `main`.
- Los cherry-picks son responsabilidad de una persona y quedan auditables en el historial.
