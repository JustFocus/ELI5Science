// Route helpers for the app under test, so specs never hard-code URLs.

export const routes = {
  home: () => '/',
  article: (id: number | string) => `/articles/${id}`,
  annotation: (articleId: number | string, annotationId: number | string) =>
    `/articles/${articleId}/annotations/${annotationId}`,
  newArticle: () => '/articles/new',
  user: (id: number | string) => `/users/${id}`,
  login: () => '/session/new',
  signup: () => '/users/new',
};
