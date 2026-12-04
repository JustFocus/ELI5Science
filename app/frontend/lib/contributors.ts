import type { Annotation, Id, User } from "~/types/api";

/**
 * The people who explained passages of an article: each annotation author
 * once, most annotations first, ties in order of their first annotation in
 * the body.
 */
export function annotationContributors(annotations: readonly Annotation[]): User[] {
  const byId = new Map<Id, { user: User; count: number }>();
  for (const { user } of annotations) {
    const entry = byId.get(user.id);
    if (entry) {
      entry.count += 1;
    } else {
      byId.set(user.id, { user, count: 1 });
    }
  }
  // Map iteration follows insertion (first appearance) and sort is stable.
  return [...byId.values()].sort((a, b) => b.count - a.count).map((entry) => entry.user);
}
