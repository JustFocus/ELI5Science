import { useState, type ReactNode } from "react";
import { Link } from "react-router";
import { VoteButtons } from "~/components/votes/VoteButtons";
import planet from "~/images/planet-saturn.png";
import { countLabel } from "~/lib/countLabel";
import { readingTimeLabel } from "~/lib/readingTime";
import type { ArticleSummary } from "~/types/api";

interface ArticleCardProps {
  article: ArticleSummary;
  /** "featured": large card with the cover beside the text (the newest article on home). */
  variant?: "featured" | "compact";
  /** Controls placed above the card's stretched link, e.g. the owner's Delete button. */
  actions?: ReactNode;
}

/**
 * Summary card used on the home and profile pages. The title link stretches over
 * the whole card, so the card is one click target with one accessible link.
 */
export function ArticleCard({ article, variant = "compact", actions }: ArticleCardProps) {
  const titleId = `article-${article.id}-title`;

  return (
    <article className={`article-card article-card-${variant}`} aria-labelledby={titleId}>
      {variant === "featured" && article.image_link && (
        <CardImage src={article.image_link} className="article-card-cover" />
      )}
      <div className="article-card-text">
        <p className="article-card-meta">
          {article.user.expertise && <span className="article-card-expertise">{article.user.expertise}</span>}
          {article.user.expertise && " · "}
          {article.user.username}
          {" · "}
          {readingTimeLabel(article.word_count)}
        </p>
        <h3 id={titleId} className="article-card-title">
          <Link className="article-card-link" to={`/articles/${article.id}`}>
            {article.title}
          </Link>
        </h3>
        <p className="article-card-excerpt">{article.excerpt}</p>
        <div className="article-card-stats">
          <span>{countLabel(article.annotations_count, "annotation")}</span>
          <span>{countLabel(article.comments_count, "comment")}</span>
          <VoteButtons votes={article.votes} noun="article" />
        </div>
        {actions && <div className="article-card-actions">{actions}</div>}
      </div>
      {variant === "compact" &&
        (article.image_link ? (
          <CardImage src={article.image_link} className="article-card-thumb" />
        ) : (
          <div className="article-card-thumb article-card-thumb-empty" aria-hidden="true">
            <img src={planet} alt="" width={40} height={40} />
          </div>
        ))}
    </article>
  );
}

/** Decorative cover image. A link that fails to load collapses to the empty placeholder. */
function CardImage({ src, className }: { src: string; className: string }) {
  const [failed, setFailed] = useState(false);
  if (failed) {
    return (
      <div className={`${className} article-card-thumb-empty`} aria-hidden="true">
        <img src={planet} alt="" width={40} height={40} />
      </div>
    );
  }
  return (
    <img
      className={className}
      src={src}
      alt=""
      referrerPolicy="no-referrer"
      onError={() => { setFailed(true); }}
    />
  );
}
