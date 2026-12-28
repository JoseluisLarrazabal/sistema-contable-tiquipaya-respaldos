# Respaldos del Sistema Contable SMTT

Repositorio **público** desde el 28-dic-2026, para que GitHub lo corra sin costo. **Aquí no se guarda ningún respaldo:** van cifrados a Cloudflare R2, que es privado. No tiene código del sistema.

## Qué hace
Cada día a las 03:17 (hora de La Paz) el workflow `respaldo`:
1. Vuelca con la CLI de Supabase (`respaldar.sh`): los datos de `app` y `auth`, el esquema de `app` y `public`, los roles, la lista de versiones de migraciones y el historial completo `migraciones.sql` (esquema y filas, se carga tal cual en una base vacía; trae el SQL de cada migración, para reconstruir sin el repo de código). Falla si el volcado sale casi vacío o si las migraciones cambiaron durante el volcado.
   **TLS.** `PGSSLMODE=require` solo cubre a `psql`: la CLI 3.5.0 genera un script de `pg_dump` que exporta solo `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD` y `PGDATABASE`, así que ni esa variable ni `?sslmode=require` llegan al volcado. Lo que obliga TLS en el volcado es activar «Enforce SSL» en Supabase (Database → Settings → SSL Configuration). Es un requisito de configuración, también al crear un proyecto nuevo.
2. Empaqueta todo en un tar y lo cifra con `age` (llave pública en la variable `AGE_RECIPIENT`).
3. Lo sube a Cloudflare R2: siempre a `diario/` y a `mensual/` si ese mes todavía no tiene ninguna. Nunca pisa una copia anterior.

**Avisos.** Si una corrida falla, GitHub avisa por correo a quien editó por última vez el cron del workflow (no necesariamente al dueño del repo). Si la corrida no se ejecuta (workflow deshabilitado, cron que no dispara), no avisa nadie: revise de vez en cuando que haya una copia reciente en R2.

## Configuración (Settings → Secrets and variables → Actions)
| Nombre | Tipo | Qué es |
|---|---|---|
| `SUPABASE_DB_URL` | secreto | URL del pooler de sesión (puerto 5432) de producción |
| `AGE_RECIPIENT` | variable | Llave pública age. La privada la tiene el CTO y **no** está aquí |
| `R2_ACCESS_KEY_ID` | secreto | Token de R2 con permiso de escritura en el bucket |
| `R2_SECRET_ACCESS_KEY` | secreto | Su clave secreta |
| `R2_ENDPOINT` | variable | `https://<account_id>.r2.cloudflarestorage.com` |
| `R2_BUCKET` | variable | Nombre del bucket |

Si falta cualquiera de las de R2, o la subida falla, la corrida **falla**: R2 es la única copia.

**Expiración en R2:** el workflow nunca borra de R2. En Cloudflare hay que crear una regla de ciclo de vida (bucket → Settings → Object lifecycle rules) que elimine el prefijo `diario/` a los **90 días**. `mensual/` no lleva regla de borrado y conviene ponerle un bucket lock (retención) para que nadie lo borre por error.

## Correrlo a mano
Actions → `respaldo` → Run workflow. O con `gh workflow run respaldo`.

## Restaurar
El procedimiento paso a paso está en `docs/respaldo.md` del repo del sistema (`sistema-contable-tiquipaya`), junto con `scripts/restaurar-respaldo.sh`. Hace falta la llave privada age. Para reconstruir sin el repo de código, el respaldo trae `migraciones.sql`.

## Nota
Las acciones del workflow están fijadas por SHA (versión en el comentario). Para actualizarlas, cambie el SHA y verifique con `gh api repos/<dueño>/<acción>/git/ref/tags/<etiqueta>`.

`respaldar.sh` es copia idéntica de `scripts/respaldar.sh` del repo del sistema. Si se cambia uno, se cambia el otro: la prueba de restauración usa el del repo del sistema.
