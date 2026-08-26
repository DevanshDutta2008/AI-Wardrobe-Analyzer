import type { RankedItem, WardrobeItem } from "../types.js";
import { isFlattering } from "./skinTone.js";

export function frequencyScore(item: WardrobeItem): number {
  const daysSinceWorn = item.last_worn_at ? (Date.now() - new Date(item.last_worn_at).getTime()) / 86_400_000 : 9999;
  const countWeight = 1 / (1 + item.times_worn);
  const recencyWeight = Math.min(daysSinceWorn / 30, 1);
  return Number((countWeight * 0.5 + recencyWeight * 0.5).toFixed(4));
}

export function rankByDue(items: WardrobeItem[], undertone: string | null = null): RankedItem[] {
  return items
    .map((item) => {
      const dueScore = frequencyScore(item);
      const skinBonus = undertone && isFlattering(item.color_primary, undertone) ? 0.15 : 0;
      return { ...item, dueScore, skinMatch: skinBonus > 0, rankScore: dueScore + skinBonus };
    })
    .sort((a, b) => b.rankScore - a.rankScore);
}
