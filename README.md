# Respaldos del Sistema Contable SMTT

Repositorio **privado**. Guarda los respaldos cifrados de la base de producción (Supabase). No tiene código del sistema.

## Qué hace
Cada día a las 03:00 (hora de La Paz) el workflow `respaldo`:
1. Vuelca los datos de `app` y `auth`, el esquema, los roles y la lista de migraciones (`respaldar.sh`, con la CLI de Supabase).
2. Empaqueta todo en un tar y lo cifra con `age` (llave pública en la variable `AGE_RECIPIENT`).
3. Lo sube como asset de un release `respaldo-AAAA-MM-DD` de este repo.
4. Sube una segunda copia a Cloudflare R2: `diario/respaldo-AAAA-MM-DD.tar.age` y, el día 1, también `mensual/...`.
5. Borra los releases diarios de más de 30 días. El del día 1 de cada mes se conserva siempre (mínimo 5 años).

Si algo falla, el workflow falla y GitHub avisa por correo al dueño del repo.

## Configuración (Settings → Secrets and variables → Actions)
| Nombre | Tipo | Qué es |
|---|---|---|
| `SUPABASE_DB_URL` | secreto | URL del pooler de sesión (puerto 5432) de producción |
| `AGE_RECIPIENT` | variable | Llave pública age. La privada la tiene el CTO y **no** está aquí |
| `R2_ACCESS_KEY_ID` | secreto | Token de R2 con permiso de escritura en el bucket |
| `R2_SECRET_ACCESS_KEY` | secreto | Su clave secreta |
| `R2_ENDPOINT` | variable | `https://<account_id>.r2.cloudflarestorage.com` |
| `R2_BUCKET` | variable | Nombre del bucket |

Si falta alguno de los cuatro de R2, el workflow avisa con una advertencia y sigue: la copia de GitHub se hace igual. Si están todos y la subida falla, el workflow falla.

**Expiración en R2:** el workflow nunca borra de R2. En Cloudflare hay que crear una regla de ciclo de vida (bucket → Settings → Object lifecycle rules) que elimine el prefijo `diario/` a los 30 días. `mensual/` no lleva regla.

## Correrlo a mano
Actions → `respaldo` → Run workflow. O con `gh workflow run respaldo`.

## Restaurar
El procedimiento paso a paso está en `docs/respaldo.md` del repo del sistema (`sistema-contable-tiquipaya`), junto con `scripts/restaurar-respaldo.sh`. Hace falta la llave privada age.

## Nota
`respaldar.sh` es copia idéntica de `scripts/respaldar.sh` del repo del sistema. Si se cambia uno, se cambia el otro: la prueba de restauración usa el del repo del sistema.
