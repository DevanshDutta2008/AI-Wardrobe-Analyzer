import express from "express";
import { pool } from "../db.js";
import { requireUser, type UserRequest } from "../middleware.js";
import { suggestOutfit } from "../services/pairing.js";
import type { WardrobeItem } from "../types.js";

const router = express.Router();
const user = (req: express.Request) => (req as UserRequest).userId;
router.use(requireUser);

router.get("/", async (req, res, next) => {
  try {
    const [items, setting] = await Promise.all([
      pool.query<WardrobeItem>(`SELECT id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version FROM items WHERE user_id = $1 AND status = 'clean'`, [user(req)]),
      pool.query<{ value: string | null }>("SELECT value FROM settings WHERE user_id = $1 AND key = 'skin_tone'", [user(req)]),
    ]);
    return res.json(suggestOutfit(items.rows, setting.rows[0]?.value ?? null));
  } catch (error) { return next(error); }
});
export { router as suggestionsRouter };
