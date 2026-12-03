import { errorMessage } from "~/components/article/BodyForm";
import { VoteButtons } from "~/components/votes/VoteButtons";
import { voteHint } from "~/components/votes/voteHint";
import { useViewer } from "~/hooks/useViewer";
import { useArticleVote } from "~/queries";
import type { Article } from "~/types/api";

/** Like/dislike breakdown of the article, votable by anyone logged in but its author. */
export function ArticleVotes({ article }: { article: Article }) {
  const viewer = useViewer();
  const vote = useArticleVote(article.id);
  const hint = voteHint(viewer.user, article.user, "article");

  return (
    <div className="art-votes">
      <VoteButtons
        votes={article.votes}
        noun="article"
        onVote={hint ? undefined : (value) => { vote.mutate(value); }}
        pending={vote.isPending}
        readOnlyHint={hint}
      />
      {vote.error != null && (
        <p className="form-error" role="alert">
          {errorMessage(vote.error)}
        </p>
      )}
    </div>
  );
}
