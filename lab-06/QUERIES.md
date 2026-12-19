### Error rate by environment
Query:
```promql
sum by (env) (rate(app_errors_total{student="Xemii16"}[1d])) / sum by (env) (rate(app_requests_total{student="Xemii16"}[1d]))
```
Answer: integration	0.07796610169491526	
### p95 latency from your histogram
Query:
```promql
histogram_quantile(0.95, sum by (le, env) (rate(app_request_seconds_bucket{student="Xemii16"}[10m])))
```
Answer: integration	0.00475
### total errors
Query:
```promql
sum by (env) (app_errors_total{student="Xemii16"}[1d])
```
Answer: integration	23	