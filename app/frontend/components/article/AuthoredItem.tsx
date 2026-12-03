import type { ReactNode } from "react";
import { Link } from "react-router";
import { RelativeTime } from "~/components/RelativeTime";
import type { User } from "~/types/api";

/** "Name · Expertise": the author link, with the expertise shown exactly once. */
export function Byline({ user }: { user: User }) {
  return (
    <>
      <Link className="byline-name" to={`/users/${user.id}`}>
        {user.username}
      </Link>
      {user.expertise && <span className="byline-expertise"> · {user.expertise}</span>}
    </>
  );
}

interface AuthoredItemProps {
  user: User;
  body: string;
  createdAt: string;
  /** Show the owner-only Delete button. */
  canDelete: boolean;
  /** Text of the confirm dialog shown before deleting. */
  confirmMessage: string;
  onDelete: () => void;
  deleting?: boolean;
  /** Shown under the text, e.g. the comment's votes. */
  footer?: ReactNode;
}

/** One comment or improvement: author, expertise, date, owner-only Delete, then the text. */
export function AuthoredItem({ user, body, createdAt, canDelete, confirmMessage, onDelete, deleting, footer }: AuthoredItemProps) {
  return (
    <li className="authored-item">
      <p className="authored-item-meta">
        <Byline user={user} />
        {" · "}
        <RelativeTime iso={createdAt} />
        {canDelete && (
          <>
            {" · "}
            <button
              type="button"
              className="text-button text-button-danger"
              disabled={deleting}
              onClick={() => {
                if (window.confirm(confirmMessage)) onDelete();
              }}
            >
              Delete
            </button>
          </>
        )}
      </p>
      <p className="authored-item-body">{body}</p>
      {footer && <div className="authored-item-foot">{footer}</div>}
    </li>
  );
}
