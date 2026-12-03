import { AuthoredItem } from "~/components/article/AuthoredItem";
import { BodyForm, errorMessage } from "~/components/article/BodyForm";
import { useViewer } from "~/hooks/useViewer";
import { countLabel } from "~/lib/countLabel";
import { useCreateImprovement, useDeleteImprovement } from "~/queries";
import type { Annotation } from "~/types/api";

/** Improvements of one annotation: count heading, list, then the form (or login prompt). */
export function ImprovementSection({ annotation }: { annotation: Annotation }) {
  const viewer = useViewer();
  const create = useCreateImprovement(annotation.article_id, annotation.id);
  const remove = useDeleteImprovement(annotation.article_id, annotation.id);
  const headingId = `improvements-heading-${annotation.id}`;

  return (
    <section className="improv-sec" aria-labelledby={headingId}>
      <h3 id={headingId} className="improv-heading">
        {countLabel(annotation.improvements.length, "suggested improvement")}
      </h3>
      {remove.error != null && (
        <p className="form-error" role="alert">
          {errorMessage(remove.error)}
        </p>
      )}
      <ul className="authored-list improv-list">
        {annotation.improvements.map((improvement) => (
          <AuthoredItem
            key={improvement.id}
            user={improvement.user}
            body={improvement.body}
            createdAt={improvement.created_at}
            canDelete={viewer.user?.id === improvement.user.id}
            confirmMessage="Are you sure you want to delete your improvement?"
            onDelete={() => { remove.mutate(improvement.id); }}
            deleting={remove.isPending && remove.variables === improvement.id}
          />
        ))}
      </ul>
      <BodyForm
        placeholder="Suggest an improvement..."
        submitLabel="Suggest"
        loginPrompt="Log in to suggest an improvement"
        onSubmit={(body) => create.mutateAsync({ body })}
        isPending={create.isPending}
        error={create.error}
      />
    </section>
  );
}
