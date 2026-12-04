import { describe, expect, it } from "vitest";
import type { Annotation, User } from "~/types/api";
import { annotationContributors } from "./contributors";

const ada: User = { id: 1, username: "ada", expertise: "Physicist" };
const carl: User = { id: 2, username: "carl_s", expertise: null };
const guest: User = { id: 3, username: "guest_user", expertise: null };

let nextId = 1;
function by(user: User): Annotation {
  const id = nextId++;
  return {
    id,
    article_id: 1,
    selection_start: id * 10,
    selection_length: 5,
    body: "Explained.",
    user,
    improvements: [],
    created_at: "2026-03-02T19:00:00.000Z",
  };
}

describe("annotationContributors", () => {
  it("is empty when there are no annotations", () => {
    expect(annotationContributors([])).toEqual([]);
  });

  it("lists each author once", () => {
    expect(annotationContributors([by(ada), by(ada), by(ada)])).toEqual([ada]);
  });

  it("puts the most prolific first and breaks ties by first appearance", () => {
    const annotations = [by(carl), by(guest), by(ada), by(guest), by(ada), by(carl), by(ada)];
    expect(annotationContributors(annotations)).toEqual([ada, carl, guest]);
  });

  it("keeps body order when everyone wrote one", () => {
    expect(annotationContributors([by(guest), by(ada), by(carl)])).toEqual([guest, ada, carl]);
  });
});
