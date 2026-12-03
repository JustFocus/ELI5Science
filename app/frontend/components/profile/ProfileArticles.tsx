import { Link } from "react-router";
import { ArticleCard } from "~/components/ArticleCard";
import type { ArticleSummary, Id } from "~/types/api";

interface ProfileArticlesProps {
  articles: ArticleSummary[];
  /** The viewer owns this profile: show "Write an article" and a Delete button per article. */
  isOwner: boolean;
  /** Article whose delete request is in flight. */
  deletingId?: Id;
  onDelete: (article: ArticleSummary) => void;
}

/** The user's articles as cards, newest first, with owner controls. */
export function ProfileArticles({ articles, isOwner, deletingId, onDelete }: ProfileArticlesProps) {
  return (
    <section className="profile-articles" aria-labelledby="profile-articles-title">
      <div className="profile-articles-head">
        <h2 id="profile-articles-title" className="section-eyebrow">
          Articles
        </h2>
        {isOwner && (
          <Link className="btn btn-primary btn-sm" to="/articles/new">
            Write an article
          </Link>
        )}
      </div>
      {articles.length === 0 ? (
        <p className="profile-empty">No articles yet.</p>
      ) : (
        <div className="article-grid">
          {articles.map((article) => (
            <ArticleCard
              key={article.id}
              article={article}
              actions={
                isOwner && (
                  <button
                    type="button"
                    className="text-button text-button-danger"
                    aria-label={`Delete ${article.title}`}
                    disabled={deletingId === article.id}
                    onClick={() => { onDelete(article); }}
                  >
                    Delete
                  </button>
                )
              }
            />
          ))}
        </div>
      )}
    </section>
  );
}
