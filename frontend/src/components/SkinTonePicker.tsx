import { useEffect, useState } from "react";
import { getSkinTone, setSkinTone, type SkinTone } from "../api";
const OPTIONS: Array<{ value: Exclude<SkinTone, null>; label: string }> = [{ value: "warm", label: "Warm undertone" }, { value: "cool", label: "Cool undertone" }, { value: "neutral", label: "Neutral undertone" }];
export default function SkinTonePicker() {
  const [value, setValue] = useState<SkinTone>(null); const [saving, setSaving] = useState(false); const [error, setError] = useState<string | null>(null);
  useEffect(() => { void getSkinTone().then((data) => setValue(data.skin_tone)).catch(() => setError("Unavailable")); }, []);
  async function handleChange(event: React.ChangeEvent<HTMLSelectElement>) { const next = (event.target.value || null) as SkinTone; setValue(next); setSaving(true); setError(null); try { await setSkinTone(next); } catch (e) { setError(e instanceof Error ? "Not saved" : "Not saved"); } finally { setSaving(false); } }
  return <div style={{ display: "flex", alignItems: "center", gap: 8 }}><label htmlFor="skin-tone" style={{ fontFamily: "var(--mono)", fontSize: 11, opacity: 0.7 }}>Skin tone:</label><select id="skin-tone" value={value ?? ""} onChange={handleChange} disabled={saving} style={{ fontFamily: "var(--mono)", fontSize: 11, padding: "4px 6px", border: "1px solid var(--ink)", background: "var(--paper)" }}><option value="">not set</option>{OPTIONS.map((option) => <option key={option.value} value={option.value}>{option.label}</option>)}</select>{saving && <span className="saving">saving…</span>}{error && <span className="form-error">{error}</span>}</div>;
}
