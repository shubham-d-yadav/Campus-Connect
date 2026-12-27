import http from "k6/http";
import { check, sleep } from "k6";

const BASE = __ENV.CAMPUSCONNECT_BASE_URL || "http://localhost:8080/CampusConnect";

export const options = {
  scenarios: {
    smoke: {
      executor: "constant-vus",
      vus: 2,
      duration: "15s",
      startTime: "0s",
    },
    baseline: {
      executor: "constant-vus",
      vus: 15,
      duration: "30s",
      startTime: "15s",
    },
    load: {
      executor: "ramping-vus",
      startVUs: 10,
      stages: [
        { duration: "20s", target: 40 },
        { duration: "40s", target: 40 },
        { duration: "20s", target: 0 },
      ],
      startTime: "45s",
    },
    spike: {
      executor: "ramping-vus",
      startVUs: 5,
      stages: [
        { duration: "10s", target: 80 },
        { duration: "20s", target: 80 },
        { duration: "10s", target: 5 },
      ],
      startTime: "125s",
    },
    soak: {
      executor: "constant-vus",
      vus: 20,
      duration: "120s",
      startTime: "165s",
    },
  },
  thresholds: {
    http_req_failed: ["rate<0.01"],
    http_req_duration: ["p(95)<500"],
  },
};

export default function () {
  const health = http.get(`${BASE}/health`);
  check(health, { "health 200": (r) => r.status === 200 });

  const home = http.get(`${BASE}/events`);
  check(home, { "events 200": (r) => r.status === 200 });

  const loginPage = http.get(`${BASE}/login`);
  check(loginPage, { "login 200": (r) => r.status === 200 });

  sleep(0.5);
}
