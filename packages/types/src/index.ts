export interface Anchor {
  id: string;
  title: string;
  lat: number;
  lon: number;
  createdAt: string;
}

export interface Comment {
  id: string;
  anchorId: string;
  text: string;
  createdAt: string;
}

export interface CreateAnchorInput {
  title: string;
  lat: number;
  lon: number;
}

export interface CreateCommentInput {
  anchorId: string;
  text: string;
}
