import type { User } from "~/types/api";

/**
 * Tooltip for a read-only vote breakdown: why the viewer cannot vote on content
 * by `author`. Undefined when they can.
 */
export function voteHint(viewer: User | null, author: User, noun: string): string | undefined {
  if (!viewer) return "Log in to vote";
  if (viewer.id === author.id) return `You can't vote on your own ${noun}`;
  return undefined;
}
