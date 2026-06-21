from typing import Any

from database import get_db


def build_schema_snapshot() -> dict[str, Any]:
    """Return a compact schema snapshot used by the text-to-SQL prompt pipeline."""
    with get_db() as conn:
        cursor = conn.cursor()

        cursor.execute(
            """
            SELECT
                c.TABLE_SCHEMA,
                c.TABLE_NAME,
                c.COLUMN_NAME,
                c.DATA_TYPE,
                c.IS_NULLABLE,
                c.ORDINAL_POSITION
            FROM INFORMATION_SCHEMA.COLUMNS c
            INNER JOIN INFORMATION_SCHEMA.TABLES t
                ON c.TABLE_SCHEMA = t.TABLE_SCHEMA
               AND c.TABLE_NAME = t.TABLE_NAME
            WHERE t.TABLE_TYPE = 'BASE TABLE'
              AND c.TABLE_SCHEMA = 'dbo'
            ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION
            """
        )
        column_rows = cursor.fetchall()

        cursor.execute(
            """
            SELECT
                tc.TABLE_SCHEMA,
                tc.TABLE_NAME,
                kcu.COLUMN_NAME
            FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
            INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
                ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
               AND tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
            WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
              AND tc.TABLE_SCHEMA = 'dbo'
            ORDER BY tc.TABLE_NAME, kcu.ORDINAL_POSITION
            """
        )
        pk_rows = cursor.fetchall()

        cursor.execute(
            """
            SELECT
                s1.name AS FROM_SCHEMA,
                t1.name AS FROM_TABLE,
                c1.name AS FROM_COLUMN,
                s2.name AS TO_SCHEMA,
                t2.name AS TO_TABLE,
                c2.name AS TO_COLUMN
            FROM sys.foreign_key_columns fkc
            INNER JOIN sys.tables t1 ON fkc.parent_object_id = t1.object_id
            INNER JOIN sys.schemas s1 ON t1.schema_id = s1.schema_id
            INNER JOIN sys.columns c1
                ON c1.object_id = t1.object_id
               AND c1.column_id = fkc.parent_column_id
            INNER JOIN sys.tables t2 ON fkc.referenced_object_id = t2.object_id
            INNER JOIN sys.schemas s2 ON t2.schema_id = s2.schema_id
            INNER JOIN sys.columns c2
                ON c2.object_id = t2.object_id
               AND c2.column_id = fkc.referenced_column_id
            WHERE s1.name = 'dbo' AND s2.name = 'dbo'
            ORDER BY t1.name, c1.name
            """
        )
        fk_rows = cursor.fetchall()

    tables: dict[str, dict[str, Any]] = {}
    for row in column_rows:
        table_key = f"{row.TABLE_SCHEMA}.{row.TABLE_NAME}"
        if table_key not in tables:
            tables[table_key] = {
                "schema": row.TABLE_SCHEMA,
                "name": row.TABLE_NAME,
                "columns": [],
                "primary_keys": [],
            }

        tables[table_key]["columns"].append(
            {
                "name": row.COLUMN_NAME,
                "data_type": row.DATA_TYPE,
                "nullable": str(row.IS_NULLABLE).upper() == "YES",
                "ordinal": int(row.ORDINAL_POSITION),
            }
        )

    for row in pk_rows:
        table_key = f"{row.TABLE_SCHEMA}.{row.TABLE_NAME}"
        if table_key in tables:
            tables[table_key]["primary_keys"].append(row.COLUMN_NAME)

    foreign_keys: list[dict[str, str]] = []
    for row in fk_rows:
        foreign_keys.append(
            {
                "from": f"{row.FROM_SCHEMA}.{row.FROM_TABLE}.{row.FROM_COLUMN}",
                "to": f"{row.TO_SCHEMA}.{row.TO_TABLE}.{row.TO_COLUMN}",
            }
        )

    return {
        "table_count": len(tables),
        "tables": list(tables.values()),
        "foreign_keys": foreign_keys,
    }
