import { randomUUID } from "node:crypto";
import type { Anchor, Comment, CreateAnchorInput, CreateCommentInput } from "@civiclens/types";

const anchors: Anchor[] = [];
const comments: Comment[] = [];

const toRadians = (degrees: number): number => (degrees * Math.PI) / 180;

const distanceMeters = (lat1: number, lon1: number, lat2: number, lon2: number): number => {
  const earthRadius = 6371000;
  const dLat = toRadians(lat2 - lat1);
  const dLon = toRadians(lon2 - lon1);

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRadians(lat1)) * Math.cos(toRadians(lat2)) * Math.sin(dLon / 2) * Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadius * c;
};

export const createAnchor = (input: CreateAnchorInput): Anchor => {
  const anchor: Anchor = {
    id: randomUUID(),
    title: input.title,
    lat: input.lat,
    lon: input.lon,
    createdAt: new Date().toISOString()
  };

  anchors.push(anchor);
  return anchor;
};

export const createComment = (input: CreateCommentInput): Comment => {
  const anchorExists = anchors.some((anchor) => anchor.id === input.anchorId);
  if (!anchorExists) {
    throw new Error("Anchor not found");
  }

  const comment: Comment = {
    id: randomUUID(),
    anchorId: input.anchorId,
    text: input.text,
    createdAt: new Date().toISOString()
  };

  comments.push(comment);
  return comment;
};

export const getNearbyAnchors = (lat: number, lon: number, radius: number): Anchor[] => {
  return anchors.filter((anchor) => distanceMeters(lat, lon, anchor.lat, anchor.lon) <= radius);
};

export const getCommentsByAnchorId = (anchorId: string): Comment[] => {
  return comments.filter((comment) => comment.anchorId === anchorId);
};
