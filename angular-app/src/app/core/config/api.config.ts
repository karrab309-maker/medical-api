export const apiConfig = {
  baseUrl: 'http://localhost:8000/api',
  /** Base URL du serveur Laravel (sans /api) pour les URLs des fichiers (ex. photos pansement). */
  get storageBaseUrl(): string {
    return this.baseUrl.replace(/\/api\/?$/, '');
  },
};
