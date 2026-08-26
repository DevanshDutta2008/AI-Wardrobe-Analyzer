import type { RankedItem, WardrobeItem } from "../types.js";
import { rankByDue } from "./scoring.js";

const NEUTRALS = ["white", "black", "navy blue", "beige", "grey", "olive", "brown"];
const COMPLEMENTS: Record<string, string[]> = {
  "navy blue": ["white", "beige", "brown", "grey"], black: ["white", "grey", "beige"],
  white: ["navy blue", "black", "olive", "brown", "grey"], olive: ["white", "beige", "black"],
  beige: ["navy blue", "black", "brown", "olive"], brown: ["white", "beige", "navy blue"],
  grey: ["black", "navy blue", "white"], red: ["black", "white", "navy blue"], maroon: ["beige", "white", "grey"],
};
const FORMALITY_RANK = { casual: 0, "semi-formal": 1, formal: 2 } as const;

function colorsMatch(a: string | null, b: string | null): boolean {
  if (!a || !b) return true;
  const lowA = a.toLowerCase(); const lowB = b.toLowerCase();
  return NEUTRALS.includes(lowA) || NEUTRALS.includes(lowB) || COMPLEMENTS[lowA]?.includes(lowB) === true;
}
function formalityCompatible(a: WardrobeItem["formality"] | undefined, b: WardrobeItem["formality"] | undefined): boolean {
  return !a || !b || Math.abs(FORMALITY_RANK[a] - FORMALITY_RANK[b]) <= 1;
}
export interface OutfitSuggestion {
  top?: RankedItem; bottom: RankedItem | null; footwear: RankedItem | null; jewelry: RankedItem | null; reasoning?: string; error?: string;
}
export function suggestOutfit(items: WardrobeItem[], undertone: string | null = null): OutfitSuggestion {
  const byCategory = (category: WardrobeItem["category"]) => rankByDue(items.filter((item) => item.category === category), undertone);
  const tops = byCategory("top"); const bottoms = byCategory("bottom"); const shoes = byCategory("footwear"); const jewelry = byCategory("jewelry");
  const top = tops[0];
  if (!top) return { bottom: null, footwear: null, jewelry: null, error: "No tops in wardrobe yet." };
  const bottom = bottoms.find((item) => colorsMatch(top.color_primary, item.color_primary) && formalityCompatible(top.formality, item.formality)) ?? bottoms[0] ?? null;
  const footwear = shoes.find((item) => colorsMatch(top.color_primary, item.color_primary) && formalityCompatible(bottom?.formality ?? top.formality, item.formality)) ?? shoes[0] ?? null;
  const jewel = jewelry.find((item) => formalityCompatible(top.formality, item.formality)) ?? jewelry[0] ?? null;
  const parts = [`${top.subtype} (${top.color_primary}) is most due for a wear`];
  if (top.skinMatch) parts.push("and flatters your skin tone");
  if (bottom) parts.push(`paired with ${bottom.subtype} for a ${colorsMatch(top.color_primary, bottom.color_primary) ? "complementary" : "fallback"} color match`);
  if (footwear) parts.push(`finished with ${footwear.subtype}`);
  if (jewel) parts.push(`plus ${jewel.subtype} to match the ${top.formality} formality`);
  return { top, bottom, footwear, jewelry: jewel, reasoning: `${parts.join(", ")}.` };
}
