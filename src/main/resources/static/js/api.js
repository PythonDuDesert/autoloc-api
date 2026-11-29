const AUTH_KEY = "autoloc_auth";

const Api = {
  // JWT conservé uniquement dans sessionStorage :
  // il est propre à l'onglet et supprimé à sa fermeture.
  token: sessionStorage.getItem(AUTH_KEY),
  user: null,

  setToken(token) {
    this.token = token;
    sessionStorage.setItem(AUTH_KEY, token);
  },

  clear() {
    this.token = null;
    this.user = null;
    sessionStorage.removeItem(AUTH_KEY);
    sessionStorage.removeItem("autoloc_user");
  },

  authHeader() {
    if (!this.token) return {};

    return {
      Authorization: "Bearer " + this.token
    };
  },

  async request(path, options = {}) {
    const headers = new Headers(options.headers || {});

    headers.set("Accept", "application/json");

    // Ajout automatique du JWT à toutes les requêtes protégées
    Object.entries(this.authHeader()).forEach(([key, value]) => {
      headers.set(key, value);
    });

    if (options.body && !(options.body instanceof FormData) && typeof options.body !== "string") {
      headers.set("Content-Type", "application/json");
      options.body = JSON.stringify(options.body);
    }

    const response = await fetch(path, {
      ...options,
      headers
    });

    let body = null;
    const text = await response.text();

    if (text) {
      try {
        body = JSON.parse(text);
      } catch {
        body = text;
      }
    }

    // JWT absent, invalide ou expiré
    if (response.status === 401) {
      if (this.user) {
        window.dispatchEvent(new Event("autoloc:logout"));
      }

      throw new ApiError(
          401,
          "Authentification requise."
      );
    }

    // JWT valide mais rôle insuffisant
    if (response.status === 403) {
      throw new ApiError(
          403,
          "Accès interdit pour votre rôle."
      );
    }

    if (!response.ok) {
      throw new ApiError(
          response.status,
          body?.message || body || "Erreur serveur."
      );
    }

    return body;
  },

  async login(username, password) {

    // Appel du nouvel endpoint JWT
    const response = await this.request(
        "/api/auth/login",
        {
          method: "POST",
          body: {
            username,
            password
          }
        }
    );

    // Le backend retourne :
    // token, type, expiresIn, username, role
    this.setToken(response.token);

    this.user = {
      username: response.username,
      role: response.role
    };

    sessionStorage.setItem(
        "autoloc_user",
        JSON.stringify(this.user)
    );
  },

  async register(username, password) {
    return this.request(
        "/api/public/register",
        {
          method: "POST",
          body: {
            username,
            password
          }
        }
    );
  }
};

class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

export {
  Api,
  ApiError
};