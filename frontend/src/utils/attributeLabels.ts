// Oznake posebnih atributa

const redundantAttributes: Record<string, string[]> = {
    sastav_komisije: ["imeprezime"],
    profaktura: ["nazivkomitenta"],
    zapisnik_komisije: ["imeprezimevlasnika"],
    resenje_o_imenovanju_komisije: ["nazivdp"]
};

const derivedAttributes: Record<string, string[]> = {
    profaktura: ["ukupnacena"],
    usluga_opt: ["poslednjacena"]
};

export function getAttributeLabel(
    table: string,
    column: string,
    isGenerated: string
): string | null {

    if (isGenerated === "ALWAYS") {
        return "Generisani atribut";
    }

    if (redundantAttributes[table]?.includes(column)) {
        return "Redundantni atribut";
    }

    if (derivedAttributes[table]?.includes(column)) {
        return "Izvedeni atribut";
    }

    return null;
}