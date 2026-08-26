const PALETTES: Record<string, string[]> = {
  warm: ["olive", "brown", "mustard", "yellow", "coral", "orange", "cream", "beige", "rust", "maroon"],
  cool: ["navy blue", "black", "grey", "blue", "purple", "emerald", "white", "pink", "lavender", "maroon"],
  neutral: ["navy blue", "white", "black", "olive", "beige", "grey", "teal", "coral", "brown"],
};

export function isFlattering(color: string | null, undertone: string | null): boolean {
  return Boolean(color && undertone && PALETTES[undertone]?.includes(color.toLowerCase()));
}

export function paletteFor(undertone: string | null): string[] {
  return PALETTES[undertone ?? ""] ?? [];
}
