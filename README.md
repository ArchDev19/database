# Database schemas

Reglas de negocio dentro de la base de datos, donde ninguna aplicación cliente puede saltárselas.

| Motor | Archivos | Destacado |
|---|---|---|
| MySQL 8 | `mysql/01_schema.sql`, `02_triggers.sql`, `03_crud.sql` | `BEFORE` triggers con `SIGNAL` (stock ≥ 0, SKU inmutable), `AFTER` triggers que escriben `audit_log` en JSON y `stock_movements` con el motivo de la transacción |
| PostgreSQL 16 | `postgres/…` | Función `fn_audit()` genérica reutilizable en cualquier tabla (`TG_TABLE_NAME`, `TG_OP`, `to_jsonb`), `updated_at` automático, índice parcial |
| MongoDB 7 | `mongo/init.js` | Colección de reseñas con `$jsonSchema`, índices compuestos, CRUD y agregación |

```bash
mysql -u app -p inventory < mysql/01_schema.sql && mysql -u app -p inventory < mysql/02_triggers.sql
psql -U app -d app -f postgres/01_schema.sql -f postgres/02_triggers.sql -f postgres/03_crud.sql
mongosh mongo/init.js
```

Para probarlos sin instalar nada, levanta cada motor con Docker (por ejemplo `docker run -e POSTGRES_PASSWORD=x postgres:16`) y aplica los scripts. El CI de este repositorio los ejecuta contra MySQL 8, PostgreSQL 16 y MongoDB 7 en cada push.
