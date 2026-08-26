import { describe, expect, it } from "vitest";
import { frequencyScore, rankByDue } from "./scoring.js";
import { suggestOutfit } from "./pairing.js";
import type { WardrobeItem } from "../types.js";

function item(overrides: Partial<WardrobeItem> = {}): WardrobeItem {
  return { id: crypto.randomUUID(), category: "top", subtype: "shirt", attributes: { sleeve_length: "half", fit: "regular", pattern: "solid", collar: "collared" }, color_primary: "navy blue", color_secondary: null, fabric: "cotton", formality: "casual", season: "all", image_path: "/uploads/example.jpg", times_worn: 0, last_worn_at: null, status: "clean", created_at: "2026-01-01T00:00:00.000Z", classifier_source: "mock", classifier_model: null, classifier_prompt_version: "test", ...overrides };
}

describe("wardrobe scoring", () => {
  it("prioritizes an unworn item over a recently worn item", () => {
    const unworn = item(); const recent = item({ times_worn: 0, last_worn_at: new Date().toISOString() });
    expect(frequencyScore(unworn)).toBeGreaterThan(frequencyScore(recent));
    expect(rankByDue([recent, unworn])[0].id).toBe(unworn.id);
  });
  it("builds a compatible outfit and leaves unavailable slots empty", () => {
    const result = suggestOutfit([item(), item({ category: "bottom", subtype: "beige chinos", color_primary: "beige" }), item({ category: "footwear", subtype: "white sneaker", color_primary: "white" })]);
    expect(result.error).toBeUndefined(); expect(result.top?.subtype).toBe("shirt"); expect(result.bottom?.subtype).toBe("beige chinos"); expect(result.footwear?.subtype).toBe("white sneaker"); expect(result.jewelry).toBeNull();
  });
  it("explains when a wardrobe cannot produce a top", () => {
    expect(suggestOutfit([item({ category: "bottom" })]).error).toMatch(/No tops/);
  });
});
