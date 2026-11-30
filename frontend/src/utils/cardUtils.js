/**
 * Utility functions for payment card formatting and validation.
 */

export const CURRENCIES = ["USD", "EUR", "GBP"];

export const INITIAL_FORM = {
  cardHolderName: "",
  cardNumber: "",
  expirationDate: "",
  cvv: "",
  amount: "",
  currency: "USD",
};

/**
 * Format card number with spaces every 4 digits (e.g., 1234 5678 9012 3456)
 */
export function formatCardNumber(value) {
  const digits = value.replace(/\D/g, "").slice(0, 16);
  return digits.replace(/(\d{4})(?=\d)/g, "$1 ").trim();
}

/**
 * Format expiration date as MM/YY
 */
export function formatExpirationDate(value) {
  const digits = value.replace(/\D/g, "").slice(0, 4);
  if (digits.length >= 3) {
    return `${digits.slice(0, 2)}/${digits.slice(2, 4)}`;
  }
  return digits;
}

/**
 * Format CVV (max 3 digits)
 */
export function formatCvv(value) {
  return value.replace(/\D/g, "").slice(0, 3);
}

/**
 * Validate payment input values according to standard rules
 */
export function validatePaymentForm(form) {
  const errors = {};

  if (!form.cardHolderName.trim()) {
    errors.cardHolderName = "Cardholder name is required.";
  }

  const rawCard = form.cardNumber.replace(/\s/g, "");
  if (!/^\d{16}$/.test(rawCard)) {
    errors.cardNumber = "Card number must be 16 digits.";
  }

  if (!/^(0[1-9]|1[0-2])\/\d{2}$/.test(form.expirationDate)) {
    errors.expirationDate = "Use MM/YY format.";
  }

  if (!/^\d{3}$/.test(form.cvv)) {
    errors.cvv = "CVV must be 3 digits.";
  }

  const amt = parseFloat(form.amount);
  if (Number.isNaN(amt) || amt <= 0) {
    errors.amount = "Enter a valid amount greater than 0.";
  }

  return errors;
}
