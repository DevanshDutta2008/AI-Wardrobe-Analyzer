import "dotenv/config";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export const config = {
  port: Number(process.env.PORT ?? 4000),
  databaseUrl: process.env.DATABASE_URL ?? "postgres://wardrobe:wardrobe@localhost:5432/wardrobe",
  geminiApiKey: process.env.GEMINI_API_KEY,
  geminiModel: process.env.GEMINI_MODEL ?? "gemini-2.5-flash",
  allowedOrigin: process.env.ALLOWED_ORIGIN ?? "http://localhost:5173",
  uploadDir: path.resolve(__dirname, "..", "uploads"),
  migrationsDir: path.resolve(__dirname, "..", "migrations"),
  uploadMaxBytes: Number(process.env.UPLOAD_MAX_BYTES ?? 5 * 1024 * 1024),
};

export const DEMO_USER_ID = "00000000-0000-4000-8000-000000000001";
