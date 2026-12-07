const API_URL = "http://127.0.0.1:3001/api";

export async function apiRequest<T>(
    path: string,
    options?: RequestInit
): Promise<T> {

    const response = await fetch(
        `${API_URL}${path}`,
        {
            ...options,
            headers: {
                "Content-Type": "application/json",
                ...options?.headers
            }
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw data;
    }

    return data as T;
}