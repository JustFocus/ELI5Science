import { Link } from "react-router";
import { annotationContributors } from "~/lib/contributors";
import { countLabel } from "~/lib/countLabel";
import type { Annotation } from "~/types/api";

/** Names listed before the rest are summed up as "N others". */
const NAMED = 3;

/** "4 annotations by ada, carl_s and guest_user", with an avatar per contributor. */
export function ArticleContributors({ annotations }: { annotations: readonly Annotation[] }) {
  if (annotations.length === 0) {
    return <p className="art-contributors">No annotations yet</p>;
  }

  const contributors = annotationContributors(annotations);
  const named = contributors.slice(0, contributors.length > NAMED + 1 ? NAMED : NAMED + 1);
  const others = contributors.length - named.length;
  const links = named.map((user) => (
    <Link key={user.id} to={`/users/${user.id}`}>
      {user.username}
    </Link>
  ));

  return (
    <p className="art-contributors">
      <span className="art-contributors-avatars" aria-hidden="true">
        {contributors.slice(0, NAMED + 1).map((user) => (
          <span key={user.id} className="avatar">
            {user.username.charAt(0)}
          </span>
        ))}
      </span>
      <span>
        {countLabel(annotations.length, "annotation")} by{" "}
        {links.map((link, i) => (
          <span key={link.key}>
            {i > 0 && (i === links.length - 1 && others === 0 ? " and " : ", ")}
            {link}
          </span>
        ))}
        {others > 0 && ` and ${countLabel(others, "other")}`}
      </span>
    </p>
  );
}
