# SQL Server Meta Queries

## Tables and Columns

```sql
select schema_name(tab.schema_id) as schema_name,
    tab.name as table_name,
    col.column_id,
    col.name as column_name,
    t.name as data_type,
    col.max_length,
    col.precision,
    col.scale,
    col.is_nullable
from sys.tables as tab
    inner join sys.columns as col
        on tab.object_id = col.object_id
    left join sys.types as t
        on col.user_type_id = t.user_type_id
order by schema_name,
    table_name,
    column_id;
```

The same information via the standard `INFORMATION_SCHEMA` views:

```sql
select TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE,
       CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
from INFORMATION_SCHEMA.COLUMNS
order by TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;
```

## Row Counts of All Tables

```sql
select schema_name(t.schema_id) as schema_name,
    t.name as table_name,
    sum(p.rows) as row_count
from sys.tables t
    inner join sys.partitions p
        on t.object_id = p.object_id and p.index_id in (0, 1)
group by t.schema_id, t.name
order by row_count desc;
```

## Find a Column by Name

```sql
select schema_name(t.schema_id) as schema_name, t.name as table_name, c.name as column_name
from sys.columns c
    inner join sys.tables t on c.object_id = t.object_id
where c.name like '%CustomerId%'
order by schema_name, table_name;
```

## Search Text in Stored Procedures, Views and Functions

```sql
select schema_name(o.schema_id) as schema_name, o.name, o.type_desc
from sys.sql_modules m
    inner join sys.objects o on m.object_id = o.object_id
where m.definition like '%SearchText%';
```

## Foreign Keys

```sql
select fk.name as fk_name,
    object_name(fk.parent_object_id) as table_name,
    col_name(fkc.parent_object_id, fkc.parent_column_id) as column_name,
    object_name(fk.referenced_object_id) as referenced_table,
    col_name(fkc.referenced_object_id, fkc.referenced_column_id) as referenced_column
from sys.foreign_keys fk
    inner join sys.foreign_key_columns fkc on fk.object_id = fkc.constraint_object_id
order by table_name, fk_name;
```

SQL Server in Docker: see [Docker](../Docker/Docker.md).
