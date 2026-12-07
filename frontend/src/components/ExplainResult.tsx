export type ExplainRow = {
    "QUERY PLAN": string;
};

type Props = {
    rows: ExplainRow[] | null;
};

export default function ExplainResult({ rows }: Props) {

    if (rows === null) {
        return null;
    }

    const plan = rows
        .map(row => row["QUERY PLAN"])
        .join("\n");

    const planningTime = plan.match(
        /Planning Time:\s*([\d.]+)\s*ms/
    )?.[1];

    const executionTime = plan.match(
        /Execution Time:\s*([\d.]+)\s*ms/
    )?.[1];

    const usesIndex =
        /(?:Index Scan|Index Only Scan|Bitmap Index Scan)/.test(plan);

    const usesSeqScan = /Seq Scan/.test(plan);

    return (
        <div className="explain-result">

            <div className="explain-stats">

                <div className="explain-stat">
                    <small>Vreme planiranja</small>
                    <strong>{planningTime ?? "—"} ms</strong>
                </div>

                <div className="explain-stat">
                    <small>Vreme izvršavanja</small>
                    <strong>{executionTime ?? "—"} ms</strong>
                </div>

                <div className="explain-stat">

                    <small>Način pristupa</small>

                    <strong>
                        {usesIndex && usesSeqScan
                            ? "Kombinovani pristup"
                            : usesIndex
                                ? "Korišćenje indeksa"
                                : usesSeqScan
                                    ? "Seq Scan"
                                    : "Drugi pristup"}
                    </strong>

                </div>

            </div>

            <h3>Originalni PostgreSQL plan</h3>

            <pre className="explain-output">
                {plan}
            </pre>

        </div>
    );
}