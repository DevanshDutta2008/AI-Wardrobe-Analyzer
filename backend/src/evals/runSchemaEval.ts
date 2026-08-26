import { classificationFixtures } from "./fixtures.js";

// This lightweight, deterministic gate makes the expected labels explicit.
// Extend it with approved image/model outputs before changing the prompt/model.
const fields = ["category", "color_primary", "formality"] as const;
const expectations = classificationFixtures.reduce((total, fixture) => total + Object.keys(fixture.expected).filter((key) => fields.includes(key as (typeof fields)[number])).length, 0);
console.log(JSON.stringify({ fixtureCount: classificationFixtures.length, expectedFieldAssertions: expectations, promptVersion: "2026-08-wardrobe-v1", status: "fixture contract ready" }, null, 2));
