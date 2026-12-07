import { AlertCircle } from "lucide-react";

type Props = {
    error: unknown;
};

export default function ErrorMessage({ error }: Props) {

    if (!error) {
        return null;
    }

    const details =
        typeof error === "object" && error !== null
            ? Object.entries(error)
            : [["message", String(error)]];

    return (
        <div className="error-box">

            <h3>
                <AlertCircle size={20} />
                Greška pri izvršavanju naredbe
            </h3>

            {error instanceof Error ? (
                <p>{error.message}</p>
            ) : (
                details.map(([key, value]) => (
                    <div key={key}>
                        <strong>{key}: </strong>
                        {String(value)}
                    </div>
                ))
            )}

        </div>
    );
}