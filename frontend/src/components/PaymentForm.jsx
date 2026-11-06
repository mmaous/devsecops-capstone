import { useState } from "react";
import StatusMessage from "./StatusMessage";

const CURRENCIES = ["USD", "EUR", "GBP"];

const INITIAL_FORM = {
  cardholderName: "",
  cardNumber: "",
  expirationDate: "",
  cvv: "",
  amount: "",
  currency: "USD",
};

function validate(form) {
  const errors = {};

  if (!form.cardholderName.trim()) {
    errors.cardholderName = "Cardholder name is required.";
  }

  if (!/^\d{16}$/.test(form.cardNumber.replace(/\s/g, ""))) {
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

function Field({ label, id, error, children }) {
  return (
    <div className="space-y-1.5">
      <label
        htmlFor={id}
        className="block text-[13px] font-medium text-neutral-700"
      >
        {label}
      </label>
      {children}
      {error && (
        <p role="alert" className="text-[12px] text-red-600">
          {error}
        </p>
      )}
    </div>
  );
}

export default function PaymentForm() {
  const [form, setForm] = useState(INITIAL_FORM);
  const [errors, setErrors] = useState({});
  const [status, setStatus] = useState({ type: null, message: "" });
  const [loading, setLoading] = useState(false);

  const input = (name) =>
    [
      "w-full rounded-lg border bg-white px-3 py-2 text-[14px] text-neutral-950 outline-none",
      "placeholder:text-neutral-400",
      "transition-colors duration-150",
      errors[name]
        ? "border-red-300 focus:border-red-500 focus:ring-2 focus:ring-red-500/20"
        : "border-neutral-200 hover:border-neutral-300 focus:border-neutral-950 focus:ring-2 focus:ring-neutral-950/10",
    ].join(" ");

  function onChange(e) {
    const { name, value } = e.target;
    setForm((prev) => ({ ...prev, [name]: value }));
    // clear error once they start typing again
    if (errors[name]) {
      setErrors((prev) => {
        const next = { ...prev };
        delete next[name];
        return next;
      });
    }
  }

  async function onSubmit(e) {
    e.preventDefault();
    setStatus({ type: null, message: "" });

    const validationErrors = validate(form);
    if (Object.keys(validationErrors).length > 0) {
      setErrors(validationErrors);
      return;
    }

    setErrors({});
    setLoading(true);

    try {
      const res = await fetch("/api/payments", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          cardholderName: form.cardholderName.trim(),
          cardNumber: form.cardNumber.replace(/\s/g, ""),
          expirationDate: form.expirationDate,
          cvv: form.cvv,
          amount: parseFloat(form.amount),
          currency: form.currency,
        }),
      });

      if (!res.ok) {
        const body = await res.json().catch(() => null);
        throw new Error(body?.message || `Request failed (${res.status})`);
      }

      const data = await res.json();
      setStatus({
        type: "success",
        message: `Payment processed — Transaction ${data.transactionId}`,
      });
      setForm(INITIAL_FORM);
    } catch (err) {
      setStatus({
        type: "error",
        message: err.message || "Something went wrong. Please try again.",
      });
    } finally {
      setLoading(false);
    }
  }

  return (
    <form onSubmit={onSubmit} noValidate className="space-y-5">
      <div className="space-y-1">
        <h2 className="text-[15px] font-semibold tracking-tight text-neutral-950">
          Submit payment
        </h2>
        <p className="text-[13px] text-neutral-500">
          Enter your card details below.
        </p>
      </div>

      <div className="h-px bg-neutral-100" />

      <Field label="Cardholder Name" id="cardholderName" error={errors.cardholderName}>
        <input
          id="cardholderName"
          type="text"
          name="cardholderName"
          value={form.cardholderName}
          onChange={onChange}
          placeholder="Jane Doe"
          autoComplete="cc-name"
          className={input("cardholderName")}
        />
      </Field>

      <Field label="Card Number" id="cardNumber" error={errors.cardNumber}>
        <input
          id="cardNumber"
          type="text"
          name="cardNumber"
          value={form.cardNumber}
          onChange={onChange}
          placeholder="1234 5678 9012 3456"
          maxLength={19}
          inputMode="numeric"
          autoComplete="cc-number"
          className={input("cardNumber")}
        />
      </Field>

      <div className="grid grid-cols-2 gap-3">
        <Field label="Expiry" id="expirationDate" error={errors.expirationDate}>
          <input
            id="expirationDate"
            type="text"
            name="expirationDate"
            value={form.expirationDate}
            onChange={onChange}
            placeholder="MM/YY"
            maxLength={5}
            autoComplete="cc-exp"
            className={input("expirationDate")}
          />
        </Field>

        <Field label="CVV" id="cvv" error={errors.cvv}>
          <input
            id="cvv"
            type="text"
            name="cvv"
            value={form.cvv}
            onChange={onChange}
            placeholder="123"
            maxLength={3}
            inputMode="numeric"
            autoComplete="cc-csc"
            className={input("cvv")}
          />
        </Field>
      </div>

      <div className="grid grid-cols-5 gap-3">
        <div className="col-span-3">
          <Field label="Amount" id="amount" error={errors.amount}>
            <input
              id="amount"
              type="number"
              name="amount"
              value={form.amount}
              onChange={onChange}
              placeholder="0.00"
              min="0.01"
              step="0.01"
              className={input("amount")}
            />
          </Field>
        </div>

        <div className="col-span-2">
          <Field label="Currency" id="currency">
            <select
              id="currency"
              name="currency"
              value={form.currency}
              onChange={onChange}
              className={input("currency")}
            >
              {CURRENCIES.map((c) => (
                <option key={c} value={c}>
                  {c}
                </option>
              ))}
            </select>
          </Field>
        </div>
      </div>

      <button
        type="submit"
        disabled={loading}
        className={[
          "w-full rounded-lg px-4 py-2.5 text-[13px] font-medium text-white",
          "transition-all duration-150",
          "bg-neutral-950 hover:bg-neutral-800",
          "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-neutral-950 focus-visible:ring-offset-2",
          "disabled:cursor-not-allowed disabled:opacity-40",
        ].join(" ")}
      >
        {loading ? "Processing…" : "Submit Payment"}
      </button>

      <StatusMessage type={status.type} message={status.message} />
    </form>
  );
}
