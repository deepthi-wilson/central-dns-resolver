# ─────────────────────────────────────────────────────────────────────────────
# Secure Terraform Runner Image
# Based on the official pinned HashiCorp Terraform image.
# Never use 'latest' in production — pin to a specific version!
# ─────────────────────────────────────────────────────────────────────────────
FROM hashicorp/terraform:1.7.5

# Set working directory — bind mounts will land here
WORKDIR /workspace

# Entrypoint is already 'terraform' from the base image.
# CMD is overridden by docker-compose per service (init, plan, apply, etc.)
ENTRYPOINT ["terraform"]
