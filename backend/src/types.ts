export const ITEM_CATEGORIES = ["head", "top", "bottom", "footwear", "jewelry"] as const;
export const FORMALITIES = ["casual", "semi-formal", "formal"] as const;
export const SEASONS = ["all", "summer", "winter", "monsoon"] as const;
export const STATUSES = ["clean", "dirty"] as const;

export type ItemCategory = (typeof ITEM_CATEGORIES)[number];
export type Formality = (typeof FORMALITIES)[number];
export type Season = (typeof SEASONS)[number];
export type ItemStatus = (typeof STATUSES)[number];

export interface GarmentAttributes {
  sleeve_length: "sleeveless" | "half" | "three-quarter" | "full" | null;
  fit: "slim" | "regular" | "oversized" | null;
  pattern: "solid" | "striped" | "checked" | "printed" | null;
  collar: "collared" | "crew-neck" | "v-neck" | "hooded" | null;
}

export interface Classification {
  category: ItemCategory;
  subtype: string;
  attributes: GarmentAttributes;
  color_primary: string;
  color_secondary: string | null;
  fabric: string;
  formality: Formality;
  season: Season;
}

export interface WardrobeItem extends Classification {
  id: string;
  image_path: string;
  times_worn: number;
  last_worn_at: string | null;
  status: ItemStatus;
  created_at: string;
  classifier_source: "gemini" | "mock";
  classifier_model: string | null;
  classifier_prompt_version: string;
}

export interface RankedItem extends WardrobeItem {
  dueScore: number;
  skinMatch: boolean;
  rankScore: number;
}
