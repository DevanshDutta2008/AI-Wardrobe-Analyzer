import { useCallback, useEffect, useState } from "react";
import { getHealth, getItems, type Category } from "./api";
import UploadForm from "./components/UploadForm";
import WardrobeGrid from "./components/WardrobeGrid";
import SuggestionPanel from "./components/SuggestionPanel";
import SkinTonePicker from "./components/SkinTonePicker";

export default function App() {
  const [tab, setTab] = useState<"wardrobe" | "add" | "suggest">("wardrobe");
  const [category, setCategory] = useState<Category | "all">("all");
  const [items, setItems] = useState<Awaited<ReturnType<typeof getItems>>>([]);
  const [health, setHealth] = useState<Awaited<ReturnType<typeof getHealth>> | null>(null);
  const [error, setError] = useState<string | null>(null);
  const refresh = useCallback(async () => { try { setError(null); setItems(await getItems(category)); } catch (e) { setError(e instanceof Error ? e.message : "Unable to load your wardrobe."); } }, [category]);
  useEffect(() => { void refresh(); }, [refresh]);
  useEffect(() => { void getHealth().then(setHealth).catch(() => setError("API is unavailable. Start the backend and try again.")); }, []);
  return <div className="app-shell">
    <header className="app-header"><div><div className="app-title">WARDROBE ANALYZER</div><div className="app-subtitle">AI-tagged closet · rule-based pairing</div></div><div style={{ display: "flex", alignItems: "center", gap: 14 }}><SkinTonePicker />{health && <span className={`gemini-badge ${health.geminiConfigured ? "live" : "mock"}`}>{health.geminiConfigured ? `${health.model} live` : "mock classifier — add API key"}</span>}</div></header>
    <div className="tabs"><button className={`tab ${tab === "wardrobe" ? "active" : ""}`} onClick={() => setTab("wardrobe")}>Wardrobe</button><button className={`tab ${tab === "add" ? "active" : ""}`} onClick={() => setTab("add")}>Add item</button><button className={`tab ${tab === "suggest" ? "active" : ""}`} onClick={() => setTab("suggest")}>Today's pick</button></div>
    {error && <p className="error-banner" role="alert">{error}</p>}
    {tab === "wardrobe" && <WardrobeGrid items={items} category={category} onCategoryChange={setCategory} onChanged={refresh} />}
    {tab === "add" && <UploadForm onUploaded={() => { void refresh(); setTab("wardrobe"); }} />}
    {tab === "suggest" && <SuggestionPanel />}
  </div>;
}
