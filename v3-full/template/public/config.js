// Local development only. In the Docker image nginx answers /config.js itself,
// with the API_URL of that environment (see nginx/default.conf).
window.__APP_CONFIG__ = { apiUrl: "" };
