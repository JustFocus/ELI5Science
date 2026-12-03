import { AuthoredItem } from "~/components/article/AuthoredItem";
import { VoteButtons } from "~/components/votes/VoteButtons";
import { voteHint } from "~/components/votes/voteHint";
import { BodyForm, errorMessage } from "~/components/article/BodyForm";
import { useViewer } from "~/hooks/useViewer";
import { countLabel } from "~/lib/countLabel";
import { useCommentVote, useCreateComment, useDeleteComment } from "~/queries";
import type { Article } from "~/types/api";

/** Comments below the article: count heading, form (or login prompt), list with votes. */
export function CommentSection({ article }: { article: Article }) {
  const viewer = useViewer();
  const create = useCreateComment(article.id);
  const remove = useDeleteComment(article.id);
  const vote = useCommentVote(article.id);
  const headingId = `comments-heading-${article.id}`;

  return (
    <section className="comment-sec" aria-labelledby={headingId} data-testid="comments">
      <div className="comment-sec-head">
        <h2 id={headingId}>Discussion</h2>
        <span className="comment-count">{countLabel(article.comments.length, "comment")}</span>
      </div>
      <BodyForm
        placeholder="Add a comment..."
        submitLabel="Post"
        loginPrompt="Log in to comment"
        onSubmit={(body) => create.mutateAsync({ body })}
        isPending={create.isPending}
        error={create.error}
      />
      {[remove.error, vote.error].map(
        (error, i) =>
          error != null && (
            <p key={i} className="form-error" role="alert">
              {errorMessage(error)}
            </p>
          ),
      )}
      <ul className="authored-list">
        {article.comments.map((comment) => {
          const hint = voteHint(viewer.user, comment.user, "comment");
          return (
          <AuthoredItem
            key={comment.id}
            user={comment.user}
            body={comment.body}
            createdAt={comment.created_at}
            canDelete={viewer.user?.id === comment.user.id}
            confirmMessage="Are you sure you want to delete your comment?"
            onDelete={() => { remove.mutate(comment.id); }}
            deleting={remove.isPending && remove.variables === comment.id}
            footer={
              <VoteButtons
                votes={comment.votes}
                noun="comment"
                onVote={hint ? undefined : (value) => { vote.mutate({ commentId: comment.id, value }); }}
                pending={vote.isPending && vote.variables.commentId === comment.id}
                readOnlyHint={hint}
              />
            }
          />
          );
        })}
      </ul>
    </section>
  );
}
