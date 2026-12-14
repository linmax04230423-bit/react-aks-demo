// Local development defaults. In the container this file is replaced at start-up
// with values from the pod's environment variables (see docker/40-app-config.sh).
window.APP_CONFIG = {
  APP_ENV: 'local',
  API_BASE_PATH: 'http://localhost:5000/api',
  GREETING: 'Hello from local dev',
  BUILD_ID: 'local',
  SECRET_SET: false,
};
