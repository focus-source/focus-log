import type { JwksFetcher } from './auth/oidc.js';

export interface AppDeps {
  jwksFetcher?: JwksFetcher;
}

export interface AppEnv {
  Bindings: Env;
  Variables: {
    userId: string;
    requestId: string;
  };
}
