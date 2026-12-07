import { CheckCircle2, AlertCircle, X } from "lucide-react";

type Props = {
    message: string;
    affectedRows: number;
    onClose: () => void;
};

export default function SuccessMessage({
    message,
    affectedRows,
    onClose
}: Props) {

    const success = affectedRows > 0;

    return (
        <div className={
            success
                ? "success-box"
                : "warning-box"
        }>

            {success
                ? <CheckCircle2 size={20} />
                : <AlertCircle size={20} />
            }

            <div>
                <strong>{message}</strong>

                <div>
                    Broj obuhvaćenih redova: {affectedRows}
                </div>
            </div>

            <button
                type="button"
                className="icon-button"
                onClick={onClose}
            >
                <X size={18} />
            </button>

        </div>
    );
}