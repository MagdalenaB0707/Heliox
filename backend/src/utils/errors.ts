import { Response } from "express";

export function handleError(res: Response, error: any) {
    return res.status(400).json({
        severity: error.severity,
        message: error.message,
        code: error.code,
        detail: error.detail,
        hint: error.hint,
        schema: error.schema,
        table: error.table,
        column: error.column,
        constraint: error.constraint,
        position: error.position,
        internalPosition: error.internalPosition,
        internalQuery: error.internalQuery,
        where: error.where,
        dataType: error.dataType,
        file: error.file,
        line: error.line,
        routine: error.routine
    });
}