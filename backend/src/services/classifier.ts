import { config } from "../config.js";
import type { Classification } from "../types.js";
import { classificationJsonSchema, parseClassification } from "./validation.js";

export const CLASSIFIER_PROMPT_VERSION = "2026-08-wardrobe-v1";
const REQUEST_TIMEOUT_MS = 20_000;
const RETRYABLE_STATUS_CODES = new Set([429, 500, 502, 503, 504]);

const prompt = `You classify exactly one clothing or accessory item from an image.
Return the provided JSON schema only. Use a concrete subtype, normalized English color names, and null for non-applicable attributes.
Do not infer a brand, person's identity, gender, age, body, or skin tone.
Prompt version: ${CLASSIFIER_PROMPT_VERSION}`;

export interface ClassificationResult {
  classification: Classification;
  source: "gemini" | "mock";
  model: string | null;
}

export async function classifyImage(image: Buffer, mimeType: string): Promise<ClassificationResult> {
  if (!config.geminiApiKey) {
    return { classification: mockClassify(image), source: "mock", model: null };
  }

  const body = {
    contents: [{ parts: [{ text: prompt }, { inline_data: { mime_type: mimeType, data: image.toString("base64") } }] }],
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: classificationJsonSchema,
      temperature: 0,
    },
  };

  let lastError: Error | undefined;
  for (let attempt = 0; attempt < 3; attempt += 1) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS);
    try {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${config.geminiModel}:generateContent`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json", "x-goog-api-key": config.geminiApiKey },
          body: JSON.stringify(body),
          signal: controller.signal,
        },
      );

      if (!response.ok) {
        const detail = (await response.text()).slice(0, 500);
        const error = new Error(`Gemini API error (${response.status}): ${detail}`);
        if (!RETRYABLE_STATUS_CODES.has(response.status)) throw error;
        lastError = error;
      } else {
        const payload = (await response.json()) as { candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }> };
        const text = payload.candidates?.[0]?.content?.parts?.[0]?.text;
        if (!text) throw new Error("Gemini returned no classification candidate");
        return { classification: parseClassification(JSON.parse(text)), source: "gemini", model: config.geminiModel };
      }
    } catch (error) {
      lastError = error instanceof Error ? error : new Error("Unexpected Gemini request failure");
      if (lastError.name === "AbortError") lastError = new Error("Gemini request timed out");
      if (attempt === 2) break;
    } finally {
      clearTimeout(timer);
    }

    await new Promise((resolve) => setTimeout(resolve, 250 * 2 ** attempt));
  }
  throw lastError ?? new Error("Gemini classification failed");
}

function mockClassify(image: Buffer): Classification {
  const seed = image.length;
  const categories = ["top", "bottom", "footwear", "head", "jewelry"] as const;
  const category = categories[seed % categories.length];
  const bySubtype = {
    top: ["half-sleeve shirt", "full-sleeve shirt", "t-shirt", "hoodie"],
    bottom: ["jeans", "chinos", "shorts", "joggers"],
    footwear: ["sneaker", "loafer", "sandal", "boot"],
    head: ["cap", "sunglasses", "beanie"],
    jewelry: ["chain necklace", "ring", "bracelet", "watch"],
  };
  return {
    category,
    subtype: bySubtype[category][seed % bySubtype[category].length],
    attributes: {
      sleeve_length: category === "top" ? ["half", "full", "sleeveless"][seed % 3] as "half" | "full" | "sleeveless" : null,
      fit: category === "top" || category === "bottom" ? "regular" : null,
      pattern: "solid",
      collar: category === "top" ? "crew-neck" : null,
    },
    color_primary: ["navy blue", "white", "black", "olive", "beige"][seed % 5],
    color_secondary: null,
    fabric: category === "footwear" ? "leather" : category === "jewelry" ? "metal" : "cotton",
    formality: "casual",
    season: "all",
  };
}
