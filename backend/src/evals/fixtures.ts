export const classificationFixtures = [
  { name: "navy-shirt", expected: { category: "top", color_primary: "navy blue", formality: "casual" } },
  { name: "brown-loafer", expected: { category: "footwear", color_primary: "brown", formality: "semi-formal" } },
  { name: "silver-watch", expected: { category: "jewelry", formality: "semi-formal" } },
] as const;
