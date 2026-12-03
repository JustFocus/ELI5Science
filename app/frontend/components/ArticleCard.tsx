import { Link } from "react-router";
import { VoteButtons } from "~/components/votes/VoteButtons";
import { countLabel } from "~/lib/countLabel";
import type { ArticleSummary } from "~/types/api";

/** Summary card used on the home page; reusable for the profile page article list. */
export function ArticleCard({ article }: { article: ArticleSummary }) {
  return (
    <article className="card article-card" aria-labelledby={`article-${article.id}-title`}>
      <div className="card-body">
        <h2 id={`article-${article.id}-title`} className="article-card-title text-truncate">{article.title}</h2>
        <p className="article-card-excerpt">{article.excerpt}</p>
        <div className="article-card-stats">
          <p className="comment-count">{countLabel(article.comments_count, "Comment")}</p>
          <VoteButtons votes={article.votes} noun="article" />
        </div>
        <Link className="btn btn-primary btn-sm" to={`/articles/${article.id}`}>
          View article <span aria-hidden="true">&raquo;</span>
          <span className="visually-hidden">: {article.title}</span>
        </Link>
      </div>
    </article>
  );
}
