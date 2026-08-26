import { describe, expect, it } from "vitest";
import { parseClassification } from "./validation.js";

const valid = { category: "top", subtype: "t-shirt", attributes: { sleeve_length: "half", fit: "regular", pattern: "solid", collar: "crew-neck" }, color_primary: "navy blue", color_secondary: null, fabric: "cotton", formality: "casual", season: "summer" };
describe("classification contract", () => {
  it("accepts a complete structured classification", () => expect(parseClassification(valid)).toEqual(valid));
  it("rejects model output with unknown fields or invalid enum values", () => {
    expect(() => parseClassification({ ...valid, category: "outerwear" })).toThrow();
    expect(() => parseClassification({ ...valid, surprise: "untrusted" })).toThrow();
  });
});
