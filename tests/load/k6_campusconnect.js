import http from "k6/http";
import { check, sleep } from "k6";

const BASE = __ENV.CAMPUSCONNECT_BASE_URL || "http://localhost:8080/CampusConnect";
const EVENT_ID = __ENV.LOAD_EVENT_ID || "1";
const USER_PASS = __ENV.LOAD_USER_PASSWORD || "LoadTest@123";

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
    seat_race_200: {
      executor: "shared-iterations",
      vus: 50,
      iterations: 200,
      maxDuration: "60s",
      startTime: "125s",
    },
    soak: {
      executor: "constant-vus",
      vus: 20,
      duration: "120s",
      startTime: "185s",
    },
  },
  thresholds: {
    http_req_failed: ["rate<0.01"],
    "http_req_duration{kind:page}": ["p(95)<800"],
    "http_req_duration{kind:login}": ["p(95)<1500"],
  },
};

function extractCsrf(html) {
  const m = html.match(/name="csrfToken"\s+value="([^"]+)"/);
  return m ? m[1] : "";
}

export default function () {
  const idx = (__VU * 100 + __ITER) % 200;
  const email = `load_stu_${idx}@ltce.in`;

  const loginPage = http.get(`${BASE}/login`, { tags: { kind: "page" } });
  check(loginPage, { "login GET 200": (r) => r.status === 200 });
  const csrf = extractCsrf(loginPage.body);

  const loginRes = http.post(
    `${BASE}/login`,
    { email: email, password: USER_PASS, csrfToken: csrf },
    { headers: { Origin: "http://localhost:8080" }, tags: { kind: "login" } }
  );
  check(loginRes, { "login POST ok": (r) => r.status === 200 || r.status === 302 });

  const eventsRes = http.get(`${BASE}/events`, { tags: { kind: "page" } });
  check(eventsRes, { "events GET 200": (r) => r.status === 200 });

  const detRes = http.get(`${BASE}/event-details?id=${EVENT_ID}`, { tags: { kind: "page" } });
  check(detRes, { "event-details GET 200": (r) => r.status === 200 });
  const regCsrf = extractCsrf(detRes.body) || csrf;

  const regRes = http.post(
    `${BASE}/register-event`,
    { eventId: EVENT_ID, csrfToken: regCsrf },
    { headers: { Origin: "http://localhost:8080" }, tags: { kind: "register" } }
  );
  check(regRes, { "register POST ok": (r) => r.status === 200 || r.status === 302 });

  sleep(0.2);
}
