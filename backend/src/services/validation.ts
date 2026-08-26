import { z } from "zod";
import { FORMALITIES, ITEM_CATEGORIES, SEASONS, type Classification } from "../types.js";

const nullableEnum = <T extends readonly [string, ...string[]]>(values: T) => z.enum(values).nullable();

export const ClassificationSchema = z
  .object({
    category: z.enum(ITEM_CATEGORIES),
    subtype: z.string().trim().min(1).max(100),
    attributes: z.object({
      sleeve_length: nullableEnum(["sleeveless", "half", "three-quarter", "full"]),
      fit: nullableEnum(["slim", "regular", "oversized"]),
      pattern: nullableEnum(["solid", "striped", "checked", "printed"]),
      collar: nullableEnum(["collared", "crew-neck", "v-neck", "hooded"]),
    }),
    color_primary: z.string().trim().min(1).max(50),
    color_secondary: z.string().trim().min(1).max(50).nullable(),
    fabric: z.string().trim().min(1).max(50),
    formality: z.enum(FORMALITIES),
    season: z.enum(SEASONS),
  })
  .strict();

export const classificationJsonSchema = {
  type: "object",
  additionalProperties: false,
  required: ["category", "subtype", "attributes", "color_primary", "color_secondary", "fabric", "formality", "season"],
  properties: {
    category: { type: "string", enum: ITEM_CATEGORIES },
    subtype: { type: "string" },
    attributes: {
      type: "object",
      additionalProperties: false,
      required: ["sleeve_length", "fit", "pattern", "collar"],
      properties: {
        sleeve_length: { type: ["string", "null"], enum: ["sleeveless", "half", "three-quarter", "full", null] },
        fit: { type: ["string", "null"], enum: ["slim", "regular", "oversized", null] },
        pattern: { type: ["string", "null"], enum: ["solid", "striped", "checked", "printed", null] },
        collar: { type: ["string", "null"], enum: ["collared", "crew-neck", "v-neck", "hooded", null] },
      },
    },
    color_primary: { type: "string" },
    color_secondary: { type: ["string", "null"] },
    fabric: { type: "string" },
    formality: { type: "string", enum: FORMALITIES },
    season: { type: "string", enum: SEASONS },
  },
} as const;

export function parseClassification(value: unknown): Classification {
  return ClassificationSchema.parse(value) as Classification;
}
