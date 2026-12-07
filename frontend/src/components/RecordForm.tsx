import { useState } from "react";
import { X, Save } from "lucide-react";

import type { FormEvent } from "react";

import type { TableMetadata, RecordData } from "../types";

import ErrorMessage from "./ErrorMessage";
import { getAttributeLabel } from "../utils/attributeLabels";

type FieldMode = "omit" | "value" | "null";

type Field = {
    mode: FieldMode;
    value: string;
};

type Props = {
    metadata: TableMetadata;
    record: RecordData | null;
    onClose: () => void;
    onSave: (data: RecordData) => Promise<void>;
};

function toText(value: unknown): string {
    if (value === null || value === undefined) {
        return "";
    }

    if (typeof value === "object") {
        return JSON.stringify(value, null, 2);
    }

    return String(value);
}

export default function RecordForm({
    metadata,
    record,
    onClose,
    onSave,
}: Props) {
    const isEdit = record !== null;

    const [fields, setFields] = useState<Record<string, Field>>(() => {
        const initial: Record<string, Field> = {};

        for (const column of metadata.columns) {
            initial[column.column_name] = {
                mode: "omit",
                value: toText(record?.[column.column_name]),
            };
        }

        return initial;
    });

    const [error, setError] = useState<unknown>(null);
    const [saving, setSaving] = useState(false);

    function changeField(name: string, changes: Partial<Field>) {
        setFields((previous) => ({
            ...previous,
            [name]: {
                ...previous[name],
                ...changes,
            },
        }));
    }

    async function handleSubmit(event: FormEvent) {
        event.preventDefault();

        setError(null);
        setSaving(true);

        try {
            const data: RecordData = {};

            for (const [name, field] of Object.entries(fields)) {
                if (field.mode === "omit") {
                    continue;
                }

                if (field.mode === "null") {
                    data[name] = null;
                } else {
                    data[name] = field.value;
                }
            }

            await onSave(data);
        } catch (err) {
            setError(err);
        } finally {
            setSaving(false);
        }
    }

    return (
        <div className="modal-overlay">
            <div className="modal">
                <div className="modal-header">
                    <div>
                        <h2>
                            {isEdit ? "Izmena zapisa" : "Unos novog zapisa"}
                        </h2>

                        <p>{metadata.table}</p>
                    </div>

                    <button className="icon-button" onClick={onClose}>
                        <X size={22} />
                    </button>
                </div>

                <form onSubmit={handleSubmit} noValidate>
                    <div className="form-fields">
                        {metadata.columns.map((column) => {
                            const name = column.column_name;
                            const field = fields[name];

                            const attributeLabel = getAttributeLabel(
                                metadata.table,
                                name,
                                column.is_generated,
                            );

                            return (
                                <div className="form-field" key={name}>
                                    <div className="attribute-heading">
                                        <label>{name}</label>

                                        {attributeLabel && (
                                            <span className="attribute-badge">
                                                {attributeLabel}
                                            </span>
                                        )}
                                    </div>

                                    <small>
                                        {column.data_type}

                                        {metadata.primaryKeys.includes(name) &&
                                            " · Primarni ključ"}

                                        {column.is_nullable === "NO" &&
                                            " · NOT NULL"}
                                    </small>

                                    {column.column_default !== null && (
                                        <small>
                                            DEFAULT: {column.column_default}
                                        </small>
                                    )}

                                    <select
                                        value={field.mode}
                                        onChange={(event) =>
                                            changeField(name, {
                                                mode: event.target
                                                    .value as FieldMode,
                                            })
                                        }
                                    >
                                        <option value="omit">
                                            {isEdit
                                                ? "Bez izmene"
                                                : "Izostavi atribut"}
                                        </option>

                                        <option value="value">
                                            Unesi vrednost
                                        </option>

                                        <option value="null">
                                            Postavi NULL
                                        </option>
                                    </select>

                                    {column.udt_name === "jsonb" ||
                                    column.data_type === "text" ? (
                                        <textarea
                                            rows={4}
                                            value={field.value}
                                            onChange={(event) =>
                                                changeField(name, {
                                                    value: event.target.value,
                                                    mode: "value",
                                                })
                                            }
                                        />
                                    ) : (
                                        <input
                                            type="text"
                                            value={field.value}
                                            onChange={(event) =>
                                                changeField(name, {
                                                    value: event.target.value,
                                                    mode: "value",
                                                })
                                            }
                                        />
                                    )}
                                </div>
                            );
                        })}
                    </div>

                    <ErrorMessage error={error} />

                    <div className="modal-actions">
                        <button
                            type="button"
                            className="secondary-button"
                            onClick={onClose}
                        >
                            Otkaži
                        </button>

                        <button
                            type="submit"
                            className="primary-button"
                            disabled={saving}
                        >
                            <Save size={17} />
                            {saving ? "Izvršavanje..." : "Sačuvaj"}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
