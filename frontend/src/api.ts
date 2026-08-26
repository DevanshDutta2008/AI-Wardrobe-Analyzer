export type Category = "head" | "top" | "bottom" | "footwear" | "jewelry";
export type SkinTone = "warm" | "cool" | "neutral" | null;
export type Status = "clean" | "dirty";
export interface WardrobeItem {
  id: string; category: Category; subtype: string;
  attributes: { sleeve_length: string | null; fit: string | null; pattern: string | null; collar: string | null };
  color_primary: string; color_secondary: string | null; fabric: string;
  formality: "casual" | "semi-formal" | "formal"; season: "all" | "summer" | "winter" | "monsoon";
  image_path: string; times_worn: number; last_worn_at: string | null; status: Status; created_at: string;
  classifier_source: "gemini" | "mock"; classifier_model: string | null; classifier_prompt_version: string;
}
export type EditableClassification = Pick<WardrobeItem, "category" | "subtype" | "attributes" | "color_primary" | "color_secondary" | "fabric" | "formality" | "season">;
export interface Suggestion {
  top?: WardrobeItem; bottom: WardrobeItem | null; footwear: WardrobeItem | null; jewelry: WardrobeItem | null; reasoning?: string; error?: string;
}
interface Health { ok: boolean; geminiConfigured: boolean; model: string | null; }
const BASE = "/api";

async function request<T>(url: string, init?: RequestInit): Promise<T> {
  const response = await fetch(url, init);
  const body = await response.json().catch(() => null) as { error?: string } | T | null;
  if (!response.ok) throw new Error(body && typeof body === "object" && "error" in body ? String(body.error) : `Request failed (${response.status}).`);
  return body as T;
}
export const getHealth = () => request<Health>(`${BASE}/health`);
export const getItems = (category: Category | "all") => request<WardrobeItem[]>(category === "all" ? `${BASE}/items` : `${BASE}/items?category=${category}`);
export async function uploadItem(file: File): Promise<WardrobeItem> { const form = new FormData(); form.append("photo", file); return request(`${BASE}/items`, { method: "POST", body: form }); }
export const markWorn = (id: string) => request<WardrobeItem>(`${BASE}/items/${id}/wear`, { method: "PATCH" });
export const markWashed = (id: string) => request<WardrobeItem>(`${BASE}/items/${id}/wash`, { method: "PATCH" });
export const updateItem = (id: string, item: EditableClassification) => request<WardrobeItem>(`${BASE}/items/${id}`, { method: "PATCH", headers: { "Content-Type": "application/json" }, body: JSON.stringify(item) });
export const deleteItem = (id: string) => request<void>(`${BASE}/items/${id}`, { method: "DELETE" });
export const getSuggestion = () => request<Suggestion>(`${BASE}/suggestions`);
export const getSkinTone = () => request<{ skin_tone: SkinTone }>(`${BASE}/settings/skin-tone`);
export const setSkinTone = (skin_tone: SkinTone) => request<{ skin_tone: SkinTone }>(`${BASE}/settings/skin-tone`, { method: "PUT", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ skin_tone }) });
