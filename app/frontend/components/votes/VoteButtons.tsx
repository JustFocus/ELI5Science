import thumbsDown from "bootstrap-icons/icons/hand-thumbs-down.svg";
import thumbsDownFill from "bootstrap-icons/icons/hand-thumbs-down-fill.svg";
import thumbsUp from "bootstrap-icons/icons/hand-thumbs-up.svg";
import thumbsUpFill from "bootstrap-icons/icons/hand-thumbs-up-fill.svg";
import type { CSSProperties } from "react";
import type { Votes, VoteValue } from "~/types/api";

const CHOICES = [
  { value: "like", label: "Like", one: "like", many: "likes", icon: thumbsUp, iconFilled: thumbsUpFill },
  { value: "dislike", label: "Dislike", one: "dislike", many: "dislikes", icon: thumbsDown, iconFilled: thumbsDownFill },
] as const;

interface VoteButtonsProps {
  votes: Votes;
  /** What is voted on ("article", "comment"), for the group's accessible name. */
  noun: string;
  /**
   * Called with the new vote, or null to clear it (clicking your current vote).
   * Omit for a read-only breakdown: logged out, or the viewer's own content.
   */
  onVote?: (value: VoteValue | null) => void;
  /** A vote request is in flight: buttons are disabled until it settles. */
  pending?: boolean;
  /** Tooltip on the read-only breakdown, e.g. why it cannot be voted on. */
  readOnlyHint?: string;
}

/** Like and dislike counts, as toggle buttons when the viewer may vote. */
export function VoteButtons({ votes, noun, onVote, pending = false, readOnlyHint }: VoteButtonsProps) {
  return (
    <div className="votes" role="group" aria-label={`Votes on this ${noun}`} title={onVote ? undefined : readOnlyHint}>
      {CHOICES.map((choice) => {
        const count = choice.value === "like" ? votes.likes : votes.dislikes;
        const active = votes.mine === choice.value;
        const icon = (
          <span
            className="vote-icon"
            aria-hidden="true"
            style={{ "--vote-icon": `url("${active ? choice.iconFilled : choice.icon}")` } as CSSProperties}
          />
        );

        if (!onVote) {
          return (
            <span key={choice.value} className={`vote vote-${choice.value}`}>
              {icon}
              <span className="vote-count">
                {count}
                <span className="visually-hidden"> {count === 1 ? choice.one : choice.many}</span>
              </span>
            </span>
          );
        }
        return (
          <button
            key={choice.value}
            type="button"
            className={`vote vote-${choice.value}`}
            aria-label={`${choice.label} ${count}`}
            aria-pressed={active}
            disabled={pending}
            title={active ? `Remove your ${choice.one}` : choice.label}
            onClick={() => { onVote(active ? null : choice.value); }}
          >
            {icon}
            <span className="vote-count">{count}</span>
          </button>
        );
      })}
    </div>
  );
}
