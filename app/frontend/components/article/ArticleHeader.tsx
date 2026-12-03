import { useState } from "react";
import { Link } from "react-router";
import { ArticleVotes } from "~/components/article/ArticleVotes";
import { RelativeTime } from "~/components/RelativeTime";
import { countLabel } from "~/lib/countLabel";
import type { Article } from "~/types/api";

/**
 * Cover: the image as a banner behind the title when there is one (a link that
 * fails to load falls back to the plain header), the author's expertise, title,
 * byline and votes.
 */
export function ArticleHeader({ article }: { article: Article }) {
  const [imageFailed, setImageFailed] = useState(false);
  const showImage = article.image_link !== null && !imageFailed;

  return (
    <header className={`art-cover${showImage ? " art-cover-with-image" : ""}`}>
      {showImage && (
        <img
          className="art-cover-image"
          src={article.image_link ?? undefined}
          alt=""
          referrerPolicy="no-referrer"
          onError={() => { setImageFailed(true); }}
        />
      )}
      <div className="art-cover-text">
        {article.user.expertise && <p className="art-cover-eyebrow">{article.user.expertise}</p>}
        <h1 className="art-cover-title">{article.title}</h1>
        <div className="art-cover-meta">
          <p className="art-byline">
            By <Link to={`/users/${article.user.id}`}>{article.user.username}</Link>
            {" · "}
            <RelativeTime iso={article.created_at} />
            {" · "}
            {countLabel(article.annotations.length, "annotation")}
          </p>
          <ArticleVotes article={article} />
        </div>
      </div>
    </header>
  );
}
