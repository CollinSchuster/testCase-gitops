// Steady traffic that behaves like users: mostly following links, sometimes creating one.
import http from "k6/http";
import { check } from "k6";

const base = "http://shortener." + __ENV.TARGET;
const json = { headers: { "Content-Type": "application/json" } };

export const options = {
  noConnectionReuse: true, // so requests spread over all copies, old and new
  scenarios: {
    users: {
      executor: "constant-arrival-rate",
      rate: Number(__ENV.RATE),
      duration: __ENV.DURATION,
      preAllocatedVUs: 20,
      maxVUs: 60,
    },
  },
};

const create = () => http.post(`${base}/links`, JSON.stringify({ url: "https://example.com/load" }), json);

export function setup() {
  const codes = [];
  for (let i = 0; i < 50 && codes.length < 20; i++) {
    const response = create();
    if (response.status === 201) codes.push(response.json("code"));
  }
  if (!codes.length) throw new Error("Could not create any links");
  return codes;
}

// Logs the time of each failure, so a game day can measure how long users were affected.
function expect(response, name, status) {
  if (!check(response, { [name]: (r) => r.status === status })) {
    console.log(`FAILED ${Date.now()} ${response.status}`);
  }
}

export default function (codes) {
  if (Math.random() < 0.05) {
    expect(create(), "link created", 201);
  } else {
    const code = codes[Math.floor(Math.random() * codes.length)];
    const response = http.get(`${base}/${code}`, { redirects: 0, tags: { name: "follow" } });
    expect(response, "link followed", 307);
  }
}
