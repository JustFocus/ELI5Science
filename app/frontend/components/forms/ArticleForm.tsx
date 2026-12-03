import { useId, useState, type SyntheticEvent } from "react";
import { Link } from "react-router";
import { LOGIN_PATH } from "~/queries";
import type { CreateArticleInput } from "~/types/api";
import { TextAreaField, TextField } from "./FormField";
import {
  type ArticleField,
  type ArticleFormValues,
  type FieldMessages,
  validateArticle,
} from "./articleValidation";

const EMPTY_VALUES: ArticleFormValues = { title: "", body: "", imageLink: "" };

/** Form value key -> the request body key its messages are keyed by. */
const FIELD_KEYS: Record<keyof ArticleFormValues, ArticleField> = {
  title: "title",
  body: "body",
  imageLink: "image_link",
};

interface ArticleFormProps {
  /** null while the viewer's login state is loading. */
  signedIn: boolean | null;
  submitting: boolean;
  /** Field messages from a 422 response. */
  serverErrors: FieldMessages;
  onSubmit: (input: CreateArticleInput) => void;
}

/**
 * Title, body and optional image link for a new article. Keeps the typed values
 * across failed submits. Logged-out visitors get a login link instead of the
 * submit button.
 */
export function ArticleForm({ signedIn, submitting, serverErrors, onSubmit }: ArticleFormProps) {
  const idBase = useId();
  const [values, setValues] = useState<ArticleFormValues>(EMPTY_VALUES);
  // Set by a submit attempt that failed client-side. Once set, it is re-checked
  // on every edit so a message clears as soon as its field is fixed.
  const [clientErrors, setClientErrors] = useState<FieldMessages>({});
  // Fields edited since the last submit. A server message describes the value
  // that was submitted, so it is hidden once its field changes.
  const [editedFields, setEditedFields] = useState<ReadonlySet<ArticleField>>(new Set());

  const hasClientErrors = Object.keys(clientErrors).length > 0;
  const errors = hasClientErrors ? clientErrors : withoutFields(serverErrors, editedFields);

  function updateField(field: keyof ArticleFormValues, value: string) {
    const next = { ...values, [field]: value };
    setValues(next);
    if (hasClientErrors) setClientErrors(validateArticle(next));
    if (!editedFields.has(FIELD_KEYS[field])) setEditedFields(new Set(editedFields).add(FIELD_KEYS[field]));
  }

  function handleSubmit(event: SyntheticEvent<HTMLFormElement>) {
    event.preventDefault();
    const found = validateArticle(values);
    setClientErrors(found);
    setEditedFields(new Set());
    if (Object.keys(found).length > 0) return;

    const imageLink = values.imageLink.trim();
    onSubmit({
      title: values.title.trim(),
      body: values.body.trim(),
      image_link: imageLink === "" ? null : imageLink,
    });
  }

  return (
    <form className="form-panel-body" onSubmit={handleSubmit} noValidate>
      <TextField
        id={`${idBase}-title`}
        name="title"
        label="Title"
        placeholder="e.g. Rocket Engines"
        value={values.title}
        onChange={(event) => { updateField("title", event.target.value); }}
        error={errors.title}
        autoComplete="off"
      />

      <TextAreaField
        id={`${idBase}-body`}
        name="body"
        label="Body"
        placeholder="A rocket engine is a type of jet engine that..."
        hint="Plain text. Articles can't be edited after posting, so check it over first."
        rows={14}
        value={values.body}
        onChange={(event) => { updateField("body", event.target.value); }}
        error={errors.body}
      />

      <TextField
        id={`${idBase}-image-link`}
        name="image_link"
        label="Image link"
        hint="Optional. An http(s) link to the cover image."
        type="url"
        placeholder="https://example.com/image.jpg"
        value={values.imageLink}
        onChange={(event) => { updateField("imageLink", event.target.value); }}
        error={errors.image_link}
        autoComplete="off"
      />

      <div className="form-actions">
        {signedIn === true && (
          <button type="submit" className="btn btn-primary" disabled={submitting}>
            Publish article
          </button>
        )}
        {signedIn === false && (
          // Server-rendered login page, so a plain anchor and not a router Link.
          <a className="btn btn-primary" href={LOGIN_PATH}>
            Log in to write an article
          </a>
        )}
        <Link className="btn btn-outline-light" to="/">
          Cancel
        </Link>
      </div>
    </form>
  );
}

function withoutFields(messages: FieldMessages, fields: ReadonlySet<ArticleField>): FieldMessages {
  return Object.fromEntries(Object.entries(messages).filter(([field]) => !fields.has(field as ArticleField)));
}
