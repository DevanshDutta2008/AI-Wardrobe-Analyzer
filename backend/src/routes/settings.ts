import express from "express";
import { z } from "zod";
import { pool } from "../db.js";
import { requireUser, type UserRequest } from "../middleware.js";

const router = express.Router();
const SkinToneSchema = z.object({ skin_tone: z.enum(["warm", "cool", "neutral"]).nullable() }).strict();
const user = (req: express.Request) => (req as UserRequest).userId;
router.use(requireUser);

router.get("/skin-tone", async (req, res, next) => {
  try {
    const row = await pool.query<{ value: string | null }>("SELECT value FROM settings WHERE user_id = $1 AND key = 'skin_tone'", [user(req)]);
    return res.json({ skin_tone: row.rows[0]?.value ?? null });
  } catch (error) { return next(error); }
});

router.put("/skin-tone", async (req, res, next) => {
  try {
    const body = SkinToneSchema.safeParse(req.body);
    if (!body.success) return res.status(400).json({ error: "skin_tone must be warm, cool, neutral, or null." });
    await pool.query(
      `INSERT INTO settings (user_id, key, value) VALUES ($1, 'skin_tone', $2)
       ON CONFLICT (user_id, key) DO UPDATE SET value = EXCLUDED.value`,
      [user(req), body.data.skin_tone],
    );
    return res.json(body.data);
  } catch (error) { return next(error); }
});
export { router as settingsRouter };
