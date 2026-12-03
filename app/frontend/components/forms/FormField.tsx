import type { InputHTMLAttributes, ReactNode, TextareaHTMLAttributes } from "react";

interface FieldFrameProps {
  id: string;
  label: string;
  /** Help text under the label's control, linked with aria-describedby. */
  hint?: string;
  /** Message for the field, shown under the control and linked with aria-describedby. */
  error?: string;
  children: ReactNode;
}

function FieldFrame({ id, label, hint, error, children }: FieldFrameProps) {
  return (
    <div className="form-field">
      <label className="form-label" htmlFor={id}>
        {label}
      </label>
      {children}
      {hint && (
        <div className="form-field-hint" id={`${id}-hint`}>
          {hint}
        </div>
      )}
      {error && (
        <div className="form-field-error" id={`${id}-error`}>
          {error}
        </div>
      )}
    </div>
  );
}

/** Props shared by the controls: the ARIA wiring for the hint and the error message. */
function describedBy(id: string, hint: string | undefined, error: string | undefined) {
  const ids = [hint && `${id}-hint`, error && `${id}-error`].filter(Boolean).join(" ");
  return {
    ...(error ? { "aria-invalid": true } : {}),
    ...(ids ? { "aria-describedby": ids } : {}),
  };
}

type TextFieldProps = Omit<InputHTMLAttributes<HTMLInputElement>, "id"> & {
  id: string;
  label: string;
  hint?: string;
  error?: string;
};

/** Single-line text input with a visible label, optional hint and an inline error. */
export function TextField({ id, label, hint, error, className, ...input }: TextFieldProps) {
  return (
    <FieldFrame id={id} label={label} hint={hint} error={error}>
      <input
        {...input}
        id={id}
        type={input.type ?? "text"}
        className={`form-control${error ? " is-invalid" : ""}${className ? ` ${className}` : ""}`}
        {...describedBy(id, hint, error)}
      />
    </FieldFrame>
  );
}

type TextAreaFieldProps = Omit<TextareaHTMLAttributes<HTMLTextAreaElement>, "id"> & {
  id: string;
  label: string;
  hint?: string;
  error?: string;
};

/** Multi-line text input with a visible label, optional hint and an inline error. */
export function TextAreaField({ id, label, hint, error, className, ...textarea }: TextAreaFieldProps) {
  return (
    <FieldFrame id={id} label={label} hint={hint} error={error}>
      <textarea
        {...textarea}
        id={id}
        className={`form-control${error ? " is-invalid" : ""}${className ? ` ${className}` : ""}`}
        {...describedBy(id, hint, error)}
      />
    </FieldFrame>
  );
}
