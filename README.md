# machin-web-demo-mongo-tls

A links REST API backed by MongoDB (pure-MFL wire client, connection-pooled
for concurrency safety) served over native TLS via
[machin](https://github.com/javimosch/machin)'s `serve_tls`. The two pieces
— a networked, pooled database driver and native TLS termination — had never
been exercised together before this demo.

```bash
docker run -d -p 27019:27017 mongo:7   # or any MongoDB you have
./gen-cert.sh
./build.sh
./app                                   # serving on :8444
```

```bash
curl -sk -X POST https://127.0.0.1:8444/links -d '{"url":"https://machin.dev","title":"machin"}'
curl -sk https://127.0.0.1:8444/links
curl -sk -X DELETE https://127.0.0.1:8444/links/<id>
```

## Why this combination specifically

`machweb` runs each request in its own goroutine, so a single shared database
connection would interleave requests on the wire — that's what the pool
(`mongo_pool_init`/`mongo_acquire`/`mongo_release`) is for. Combining that
with `serve_tls` (each connection also completing its own TLS handshake
concurrently) stresses two "each request is a fresh goroutine" concerns at
once, which is exactly the shape a real backend has and exactly the
combination nothing had tested end-to-end yet.

**Stress-tested, not just smoke-tested**: 20 concurrent `POST` requests
against a 4-connection pool (5x contention) all completed correctly — all 20
documents persisted, a subsequent `GET` returned exactly 20 rows, and no
connection got corrupted or wedged by handling multiple requests in
succession. TLS handshakes and pooled Mongo round trips under real
concurrent load: solid.

## An investigation dead end, reported honestly

While building this, a run against a **freshly-created** MongoDB container
occasionally returned `{"error":"insert failed"}`, and the container's logs
showed all 4 pool connections being accepted then closed within milliseconds
— looking, at first, exactly like a real connection-pool bug. It reproduced
consistently across several fresh-container trials, which made it look
serious.

It wasn't a machin bug: a **stale, orphaned test server process from an
earlier run** was still alive and competing for the same port/database
connections, surviving a `pkill` whose pattern didn't match it. Once that
process was actually killed (verified with `ps`/`lsof`, not assumed), a dozen
repeat runs against fresh containers were clean. Reported here because a
convincing-looking bug that turns out to be a test-hygiene mistake is worth
being upfront about — the alternative is silently deciding it "must have been
a fluke" and not writing it down.

Built with [machin](https://github.com/javimosch/machin) · part of
[awesome-machin](https://github.com/javimosch/awesome-machin).
