import { randomUUID } from "node:crypto";
import { mkdir, unlink, writeFile } from "node:fs/promises";
import path from "node:path";
import express from "express";
import { fileTypeFromBuffer } from "file-type";
import multer from "multer";
import { z } from "zod";
import { config } from "../config.js";
import { pool, withTransaction } from "../db.js";
import { requireUser, type UserRequest } from "../middleware.js";
import { classifyImage, CLASSIFIER_PROMPT_VERSION } from "../services/classifier.js";
import { ClassificationSchema } from "../services/validation.js";
import { ITEM_CATEGORIES, type WardrobeItem } from "../types.js";

const router = express.Router();
const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: config.uploadMaxBytes, files: 1 } });
const permittedMimeTypes = new Set(["image/jpeg", "image/png", "image/webp"]);

interface ItemRow extends Omit<WardrobeItem, "attributes" | "created_at" | "last_worn_at"> {
  attributes: WardrobeItem["attributes"] | string;
  created_at: Date | string;
  last_worn_at: Date | string | null;
}
function toItem(row: ItemRow): WardrobeItem {
  return {
    ...row,
    attributes: typeof row.attributes === "string" ? JSON.parse(row.attributes) : row.attributes,
    created_at: new Date(row.created_at).toISOString(),
    last_worn_at: row.last_worn_at ? new Date(row.last_worn_at).toISOString() : null,
  };
}
function user(req: express.Request): string { return (req as UserRequest).userId; }

router.use(requireUser);

router.post("/", upload.single("photo"), async (req, res, next) => {
  let destination: string | undefined;
  try {
    if (!req.file) return res.status(400).json({ error: "A photo file is required (field name: photo)." });
    const detected = await fileTypeFromBuffer(req.file.buffer);
    if (!detected || !permittedMimeTypes.has(detected.mime)) {
      return res.status(415).json({ error: "Upload a valid JPEG, PNG, or WebP image." });
    }

    const result = await classifyImage(req.file.buffer, detected.mime);
    const id = randomUUID();
    const filename = `${id}.${detected.ext}`;
    destination = path.join(config.uploadDir, filename);
    await mkdir(config.uploadDir, { recursive: true });
    await writeFile(destination, req.file.buffer, { flag: "wx" });

    const item = await withTransaction(async (client) => {
      const inserted = await client.query<ItemRow>(
        `INSERT INTO items (
          id, user_id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season,
          image_path, classifier_source, classifier_model, classifier_prompt_version
        ) VALUES ($1, $2, $3, $4, $5::jsonb, $6, $7, $8, $9, $10, $11, $12, $13, $14)
        RETURNING id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season,
          image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version`,
        [
          id, user(req), result.classification.category, result.classification.subtype, JSON.stringify(result.classification.attributes),
          result.classification.color_primary, result.classification.color_secondary, result.classification.fabric,
          result.classification.formality, result.classification.season, `/uploads/${filename}`, result.source, result.model,
          CLASSIFIER_PROMPT_VERSION,
        ],
      );
      return toItem(inserted.rows[0]);
    });
    destination = undefined;
    return res.status(201).json(item);
  } catch (error) {
    if (destination) await unlink(destination).catch(() => undefined);
    return next(error);
  }
});

router.get("/", async (req, res, next) => {
  try {
    const category = req.query.category;
    if (category !== undefined && (!Array.isArray(category) && !ITEM_CATEGORIES.includes(category as (typeof ITEM_CATEGORIES)[number]))) {
      return res.status(400).json({ error: "Unknown category." });
    }
    const result = typeof category === "string"
      ? await pool.query<ItemRow>(`SELECT id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version FROM items WHERE user_id = $1 AND category = $2 ORDER BY created_at DESC`, [user(req), category])
      : await pool.query<ItemRow>(`SELECT id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version FROM items WHERE user_id = $1 ORDER BY created_at DESC`, [user(req)]);
    return res.json(result.rows.map(toItem));
  } catch (error) { return next(error); }
});

// Users can correct an AI-generated tag without re-uploading the source image.
router.patch("/:id", async (req, res, next) => {
  try {
    const id = z.string().uuid().safeParse(req.params.id);
    const classification = ClassificationSchema.safeParse(req.body);
    if (!id.success) return res.status(400).json({ error: "Invalid item id." });
    if (!classification.success) return res.status(400).json({ error: "Invalid garment details." });
    const updated = await pool.query<ItemRow>(
      `UPDATE items SET category = $3, subtype = $4, attributes = $5::jsonb, color_primary = $6,
        color_secondary = $7, fabric = $8, formality = $9, season = $10
       WHERE id = $1 AND user_id = $2
       RETURNING id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version`,
      [id.data, user(req), classification.data.category, classification.data.subtype, JSON.stringify(classification.data.attributes), classification.data.color_primary, classification.data.color_secondary, classification.data.fabric, classification.data.formality, classification.data.season],
    );
    if (!updated.rows[0]) return res.status(404).json({ error: "Item not found." });
    return res.json(toItem(updated.rows[0]));
  } catch (error) { return next(error); }
});

router.patch("/:id/wear", async (req, res, next) => {
  try {
    const id = z.string().uuid().safeParse(req.params.id);
    if (!id.success) return res.status(400).json({ error: "Invalid item id." });
    const item = await withTransaction(async (client) => {
      const updated = await client.query<ItemRow>(
        `UPDATE items SET times_worn = times_worn + 1, last_worn_at = NOW(), status = 'dirty'
         WHERE id = $1 AND user_id = $2
         RETURNING id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version`,
        [id.data, user(req)],
      );
      if (!updated.rows[0]) return null;
      await client.query("INSERT INTO wear_log (id, item_id) VALUES ($1, $2)", [randomUUID(), id.data]);
      return toItem(updated.rows[0]);
    });
    if (!item) return res.status(404).json({ error: "Item not found." });
    return res.json(item);
  } catch (error) { return next(error); }
});

router.patch("/:id/wash", async (req, res, next) => {
  try {
    const id = z.string().uuid().safeParse(req.params.id);
    if (!id.success) return res.status(400).json({ error: "Invalid item id." });
    const updated = await pool.query<ItemRow>(
      `UPDATE items SET status = 'clean' WHERE id = $1 AND user_id = $2
       RETURNING id, category, subtype, attributes, color_primary, color_secondary, fabric, formality, season, image_path, times_worn, last_worn_at, status, created_at, classifier_source, classifier_model, classifier_prompt_version`,
      [id.data, user(req)],
    );
    if (!updated.rows[0]) return res.status(404).json({ error: "Item not found." });
    return res.json(toItem(updated.rows[0]));
  } catch (error) { return next(error); }
});

router.delete("/:id", async (req, res, next) => {
  try {
    const id = z.string().uuid().safeParse(req.params.id);
    if (!id.success) return res.status(400).json({ error: "Invalid item id." });
    const deleted = await pool.query("DELETE FROM items WHERE id = $1 AND user_id = $2 RETURNING image_path", [id.data, user(req)]);
    if (!deleted.rows[0]) return res.status(404).json({ error: "Item not found." });
    const filename = path.basename(deleted.rows[0].image_path as string);
    await unlink(path.join(config.uploadDir, filename)).catch(() => undefined);
    return res.status(204).end();
  } catch (error) { return next(error); }
});

export { router as itemsRouter };
