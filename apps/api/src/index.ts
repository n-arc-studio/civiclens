import express from "express";
import {
  createAnchor,
  createComment,
  getCommentsByAnchorId,
  getNearbyAnchors
} from "@civiclens/ril-core";

const app = express();
const port = Number(process.env.PORT ?? 3001);

app.use(express.json());

app.get("/health", (_req, res) => {
  res.status(200).json({ ok: true, service: "civiclens-api" });
});

app.post("/anchors", (req, res) => {
  const { title, lat, lon } = req.body as { title?: string; lat?: number; lon?: number };

  if (!title || typeof lat !== "number" || typeof lon !== "number") {
    res.status(400).json({ error: "title, lat, lon are required" });
    return;
  }

  const anchor = createAnchor({ title, lat, lon });
  res.status(201).json(anchor);
});

app.post("/comments", (req, res) => {
  const { anchorId, text } = req.body as { anchorId?: string; text?: string };

  if (!anchorId || !text) {
    res.status(400).json({ error: "anchorId and text are required" });
    return;
  }

  try {
    const comment = createComment({ anchorId, text });
    res.status(201).json(comment);
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    res.status(404).json({ error: message });
  }
});

app.get("/anchors/nearby", (req, res) => {
  const lat = Number(req.query.lat);
  const lon = Number(req.query.lon);
  const radius = Number(req.query.radius);

  if (Number.isNaN(lat) || Number.isNaN(lon) || Number.isNaN(radius)) {
    res.status(400).json({ error: "lat, lon, radius query params are required" });
    return;
  }

  const anchors = getNearbyAnchors(lat, lon, radius);
  res.status(200).json(anchors);
});

app.get("/anchors/:id/comments", (req, res) => {
  const comments = getCommentsByAnchorId(req.params.id);
  res.status(200).json(comments);
});

app.listen(port, () => {
  console.log(`CivicLens API running on http://localhost:${port}`);
});
