import type { NextFunction, Request, Response } from "express";
import { z } from "zod";
import { DEMO_USER_ID } from "./config.js";

export interface UserRequest extends Request {
  userId: string;
}

const UserIdSchema = z.string().uuid();

// A development identity keeps data scoped per user. Replace this middleware
// with a verified session/JWT provider before deploying the application.
export function requireUser(req: Request, res: Response, next: NextFunction): void {
  const supplied = req.header("x-user-id") ?? DEMO_USER_ID;
  const parsed = UserIdSchema.safeParse(supplied);
  if (!parsed.success) {
    res.status(400).json({ error: "x-user-id must be a UUID" });
    return;
  }
  (req as UserRequest).userId = parsed.data;
  next();
}
