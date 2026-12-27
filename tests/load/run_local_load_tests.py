import concurrent.futures
import os
import statistics
import time
import urllib.error
import urllib.request

BASE = os.environ.get("CAMPUSCONNECT_BASE_URL", "http://localhost:8080/CampusConnect")
ENDPOINTS = ["/health", "/events", "/login"]


def hit_once(idx):
    path = ENDPOINTS[idx % len(ENDPOINTS)]
    t0 = time.perf_counter()
    try:
        with urllib.request.urlopen(BASE + path, timeout=10) as resp:
            resp.read()
            ok = 200 <= resp.getcode() < 400
    except Exception:
        ok = False
    return ok, (time.perf_counter() - t0) * 1000.0


def run_scenario(name, concurrency, total_requests):
    t_start = time.perf_counter()
    latencies = []
    errors = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as pool:
        for ok, ms in pool.map(hit_once, range(total_requests)):
            latencies.append(ms)
            if not ok:
                errors += 1
    elapsed = time.perf_counter() - t_start
    latencies.sort()
    p50 = statistics.median(latencies)
    p95 = latencies[min(len(latencies) - 1, int(len(latencies) * 0.95))]
    rps = total_requests / elapsed if elapsed > 0 else 0.0
    print(f"[{name}] concurrency={concurrency} reqs={total_requests} elapsed={elapsed:.2f}s rps={rps:.1f} errors={errors} p50={p50:.1f}ms p95={p95:.1f}ms")
    assert errors == 0, f"{name} had {errors} failed requests"


def main():
    print(f"Running local load scenarios against {BASE}")
    run_scenario("SMOKE", concurrency=2, total_requests=20)
    run_scenario("BASELINE", concurrency=15, total_requests=150)
    run_scenario("SPIKE", concurrency=40, total_requests=240)
    print("LOCAL LOAD TEST SCENARIOS PASSED (0 errors)!")


if __name__ == "__main__":
    main()
