export type TableInfo = {
    table_name: string;
    table_type: string;
};

export type ColumnInfo = {
    column_name: string;
    data_type: string;
    udt_name: string;
    is_nullable: string;
    column_default: string | null;
    is_generated: string;
    character_maximum_length: number | null;
};

export type TableMetadata = {
    table: string;
    columns: ColumnInfo[];
    primaryKeys: string[];
};

export type RecordData = Record<string, unknown>;

export type TableResponse = {
    rows: RecordData[];
    total: number;
    page: number;
    limit: number;
};

export type CrudResponse = {
    message: string;
    affectedRows: number;
    rows: RecordData[];
};