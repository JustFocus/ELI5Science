import { Link } from "react-router";
import { ArticleCard } from "~/components/ArticleCard";
import { ErrorState, LoadingState } from "~/components/StatusMessage";
import { useArticles } from "~/queries";

/** Route: / */
export function HomePage() {
  const articles = useArticles();
  // The newest article is featured; the rest fill the grid.
  const [featured, ...rest] = articles.data?.articles ?? [];

  return (
    <>
      <section className="hero container">
        <h1 className="hero-title">
          Hard science, <span className="hero-title-line">explained <em>like you&apos;re five.</em></span>
        </h1>
        <p className="hero-lede">
          Post articles, or select the dense parts of any article and annotate them in plain words so we can all learn together.
        </p>
        <div className="hero-actions">
          <Link className="btn btn-primary btn-lg" to="/articles/new">
            Write an article
          </Link>
          <a className="hero-secondary" href="#articles">
            Start reading
            <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M12 5v14M6 13l6 6 6-6" />
            </svg>
          </a>
        </div>
      </section>

      <section id="articles" className="container home-articles" aria-labelledby="latest-articles">
        <h2 id="latest-articles" className="section-eyebrow">
          Latest articles
        </h2>
        {articles.isPending && <LoadingState label="Loading articles..." />}
        {articles.isError && (
          <ErrorState
            title="Could not load articles"
            error={articles.error}
            onRetry={() => void articles.refetch()}
          />
        )}
        {articles.isSuccess &&
          (featured === undefined ? (
            <p className="status-message">No articles yet. Be the first to write one!</p>
          ) : (
            <>
              <ArticleCard article={featured} variant="featured" />
              {rest.length > 0 && (
                <div className="article-grid">
                  {rest.map((article) => (
                    <ArticleCard key={article.id} article={article} />
                  ))}
                </div>
              )}
            </>
          ))}
      </section>
    </>
  );
}
