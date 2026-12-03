import { countLabel } from "~/lib/countLabel";
import type { UserProfile } from "~/types/api";

/** Profile header: avatar initial, username, expertise and article count. */
export function ProfileDetails({ user }: { user: UserProfile }) {
  return (
    <header className="profile-header">
      <span className="avatar profile-avatar" aria-hidden="true">
        {user.username.charAt(0)}
      </span>
      <div className="profile-header-text">
        <p className="profile-expertise">{user.expertise ?? "No expertise given"}</p>
        <h1 className="profile-name">{user.username}</h1>
        <p className="profile-stats">{countLabel(user.articles.length, "article")}</p>
      </div>
    </header>
  );
}
