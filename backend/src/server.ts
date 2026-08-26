import { mkdir } from "node:fs/promises";
import express, { type ErrorRequestHandler } from "express";
import cors from "cors";
import multer from "multer";
import { config } from "./config.js";
import { migrate, pool } from "./db.js";
import { itemsRouter } from "./routes/items.js";
import { settingsRouter } from "./routes/settings.js";
import { suggestionsRouter } from "./routes/suggestions.js";

export function createApp(): express.Express {
  const app = express();
  app.disable("x-powered-by");
  app.use(cors({ origin: config.allowedOrigin, methods: ["GET", "POST", "PUT", "PATCH", "DELETE"] }));
  app.use(express.json({ limit: "100kb" }));
  app.use("/uploads", express.static(config.uploadDir, { fallthrough: false, maxAge: "1d" }));
  app.get("/api/health", (_req, res) => res.json({ ok: true, geminiConfigured: Boolean(config.geminiApiKey), model: config.geminiApiKey ? config.geminiModel : null }));
  app.use("/api/items", itemsRouter);
  app.use("/api/suggestions", suggestionsRouter);
  app.use("/api/settings", settingsRouter);
  const errorHandler: ErrorRequestHandler = (error, _req, res, _next) => {
    if (error instanceof multer.MulterError) return res.status(400).json({ error: `Upload failed: ${error.code}.` });
    console.error(error);
    return res.status(500).json({ error: "Something went wrong. Please try again." });
  };
  app.use(errorHandler);
  return app;
}

async function start(): Promise<void> {
  await mkdir(config.uploadDir, { recursive: true });
  await migrate();
  createApp().listen(config.port, () => console.log(`Wardrobe Analyzer API listening on :${config.port}`));
}

if (process.env.NODE_ENV !== "test") {
  start().catch(async (error) => { console.error("Unable to start API", error); await pool.end(); process.exit(1); });
}
