# Both images use Alpine 3.24 so the Python runtime matches the database image.
FROM python:3.14-alpine3.24@sha256:5862d971d1f0ae26b258cefa4e893556b1d3aba81bd2ff30888704ad378bab67 AS python_runtime
FROM postgres:17-alpine@sha256:b0f9560a2de083e2cc7382e75f808c7381a32852a7ec49117deedb300e552b24

COPY --from=python_runtime /usr/local/bin/python3 /usr/local/bin/python3.14 /usr/local/bin/
COPY --from=python_runtime /usr/local/lib/libpython3.14.so.1.0 /usr/local/lib/
COPY --from=python_runtime /usr/local/lib/python3.14/ /usr/local/lib/python3.14/

WORKDIR /demo
COPY part-5-deliverables/ part-5-deliverables/
COPY part-6-deliverables/circulation_demo.sql part-6-deliverables/circulation_demo.sql
COPY part-6-deliverables/ta-self-test/verify.py part-6-deliverables/ta-self-test/verify.py

ENV PGUSER=postgres
ENV PART6_DOCKER=1
