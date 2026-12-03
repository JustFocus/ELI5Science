import { formatRelative, formatTimestamp } from "~/lib/formatDate";

/** "2 days ago", with the exact date and time as a tooltip and in `dateTime`. */
export function RelativeTime({ iso }: { iso: string }) {
  return (
    <time dateTime={iso} title={formatTimestamp(iso)}>
      {formatRelative(iso)}
    </time>
  );
}
