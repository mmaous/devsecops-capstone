/**
 * API service client for payment transactions.
 */

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || "/api";

export async function processPayment(payload) {
  const response = await fetch(`${API_BASE_URL}/payments`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
    body: JSON.stringify(payload),
  });

  const data = await response.json().catch(() => null);

  if (!response.ok) {
    const errorMsg =
      data?.message ||
      (data?.details ? Object.values(data.details).join(", ") : null) ||
      `Payment processing failed (Status: ${response.status})`;
    throw new Error(errorMsg);
  }

  return data;
}
