# docker-image-assurance

A small, evidence-producing utility repo focused on **container image assessment and assurance** workflows.

This repository complements `docker-image-hygiene`:

- `docker-image-hygiene` = visibility + change tracking for image pulls
- `docker-image-assurance` = assessment artifacts (SBOM + vulnerability scan)

This repository does **not** attempt to enforce policy. It produces artifacts suitable for review and CI pipelines.

---

## What It Does

Given an image reference (e.g., `alpine:latest`), it produces:

- `out/sbom.json` — SBOM (Syft)
- `out/vuln.json` — vulnerability report (Grype)
- `out/summary.md` — small human-readable summary

Tools are run via Docker containers (`anchore/syft` and `anchore/grype`), so you don’t need to install Syft/Grype locally.

---

## Cross-Repository Workflow Guide

This repository participates in a larger, composable container image control chain.

For an end-to-end workflow covering hygiene, assurance, and policy enforcement, see:

- CONTAINER_IMAGE_CONTROL_CHAIN_GUIDE.md in the DevSecOps Lab Index repository

---

## Quick Start

```
make assess IMAGE=alpine:latest
```

