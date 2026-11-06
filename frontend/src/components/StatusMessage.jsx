export default function StatusMessage({ type, message }) {
  if (!message) return null;

  const base = "mt-5 rounded-lg border px-4 py-3 text-[13px] leading-snug";

  const variant =
    type === "success"
      ? "border-emerald-200 bg-emerald-50 text-emerald-800"
      : "border-red-200 bg-red-50 text-red-800";

  return (
    <div role="status" aria-live="polite" className={`${base} ${variant}`}>
      {message}
    </div>
  );
}
