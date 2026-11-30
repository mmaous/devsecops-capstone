import { useState } from "react";
import StatusMessage from "./StatusMessage";
import { processPayment } from "../services/api";
import {
  CURRENCIES,
  INITIAL_FORM,
  formatCardNumber,
  formatExpirationDate,
  formatCvv,
  validatePaymentForm,
} from "../utils/cardUtils";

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

  const inputStyle = (name) =>
    [
      "w-full rounded-lg border bg-white px-3 py-2 text-[14px] text-neutral-950 outline-none",
      "placeholder:text-neutral-400",
      "transition-colors duration-150",
      errors[name]
        ? "border-red-300 focus:border-red-500 focus:ring-2 focus:ring-red-500/20"
        : "border-neutral-200 hover:border-neutral-300 focus:border-neutral-950 focus:ring-2 focus:ring-neutral-950/10",
    ].join(" ");

  function handleChange(e) {
    const { name, value } = e.target;
    let formattedValue = value;

    if (name === "cardNumber") {
      formattedValue = formatCardNumber(value);
    } else if (name === "expirationDate") {
      formattedValue = formatExpirationDate(value);
    } else if (name === "cvv") {
      formattedValue = formatCvv(value);
    }

    setForm((prev) => ({ ...prev, [name]: formattedValue }));

    if (errors[name]) {
      setErrors((prev) => {
        const next = { ...prev };
        delete next[name];
        return next;
      });
    }
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setStatus({ type: null, message: "" });

    const validationErrors = validatePaymentForm(form);
    if (Object.keys(validationErrors).length > 0) {
      setErrors(validationErrors);
      return;
    }

    setErrors({});
    setLoading(true);

    try {
      const payload = {
        cardHolderName: form.cardHolderName.trim(),
        cardNumber: form.cardNumber.replace(/\s/g, ""),
        expirationDate: form.expirationDate,
        cvv: form.cvv,
        amount: parseFloat(form.amount),
        currency: form.currency,
      };

      const result = await processPayment(payload);
      const transactionId = result.transactionId || result.id || "OK";

      setStatus({
        type: "success",
        message: `Payment processed — Transaction ${transactionId}`,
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
    <form onSubmit={handleSubmit} noValidate className="space-y-5">
      <div className="space-y-1">
        <h2 className="text-[15px] font-semibold tracking-tight text-neutral-950">
          Submit payment
        </h2>
        <p className="text-[13px] text-neutral-500">
          Enter your card details below.
        </p>
      </div>

      <div className="h-px bg-neutral-100" />

      <Field label="Cardholder Name" id="cardHolderName" error={errors.cardHolderName}>
        <input
          id="cardHolderName"
          type="text"
          name="cardHolderName"
          value={form.cardHolderName}
          onChange={handleChange}
          placeholder="Jane Doe"
          autoComplete="cc-name"
          className={inputStyle("cardHolderName")}
        />
      </Field>

      <Field label="Card Number" id="cardNumber" error={errors.cardNumber}>
        <input
          id="cardNumber"
          type="text"
          name="cardNumber"
          value={form.cardNumber}
          onChange={handleChange}
          placeholder="1234 5678 9012 3456"
          maxLength={19}
          inputMode="numeric"
          autoComplete="cc-number"
          className={inputStyle("cardNumber")}
        />
      </Field>

      <div className="grid grid-cols-2 gap-3">
        <Field label="Expiry" id="expirationDate" error={errors.expirationDate}>
          <input
            id="expirationDate"
            type="text"
            name="expirationDate"
            value={form.expirationDate}
            onChange={handleChange}
            placeholder="MM/YY"
            maxLength={5}
            autoComplete="cc-exp"
            className={inputStyle("expirationDate")}
          />
        </Field>

        <Field label="CVV" id="cvv" error={errors.cvv}>
          <input
            id="cvv"
            type="text"
            name="cvv"
            value={form.cvv}
            onChange={handleChange}
            placeholder="123"
            maxLength={3}
            inputMode="numeric"
            autoComplete="cc-csc"
            className={inputStyle("cvv")}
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
              onChange={handleChange}
              placeholder="0.00"
              min="0.01"
              step="0.01"
              className={inputStyle("amount")}
            />
          </Field>
        </div>

        <div className="col-span-2">
          <Field label="Currency" id="currency">
            <select
              id="currency"
              name="currency"
              value={form.currency}
              onChange={handleChange}
              className={inputStyle("currency")}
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
