
## INSTRUCTION.md
```
# docker-image-assurance — Instructions

This repo provides a repeatable workflow to produce **image assurance artifacts**:
- SBOM generation (Syft)
- Vulnerability scanning (Grype)
- A minimal summary for review

The workflow is intentionally evidence-focused, not enforcement-focused.

---

## Preconditions

- Docker installed and running:
  ```
  docker info

