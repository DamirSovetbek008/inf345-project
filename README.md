# INF 345 Project

## Overview

A simple HTTP service written in Python 3 for the INF 345 DevOps course. It uses only the Python standard library; no third-party dependencies are required.

- `GET /` returns HTTP 200 with `INF 345 Project`.
- `GET /healthz` returns HTTP 200 with `OK` for health checks.
- Other paths return HTTP 404.

## Run

From the repository root, start the service:

```bash
bash scripts/run.sh
```

The service uses the `PORT` environment variable and defaults to port `8080`. Open `http://localhost:8080/`.

To use a different port:

```bash
PORT=9999 bash scripts/run.sh
```

Stop the service with Ctrl+C.

## Health Check

```bash
curl http://localhost:8080/healthz
```

Expected response: `OK` with HTTP 200.

## Testing

Run the three automated HTTP tests from the repository root:

```bash
bash scripts/test.sh
```

The tests start their own server on a free local port, check the health status, health response body, and home response, then stop the server.

A successful run exits with code 0 and prints:

```text
TESTS: 3/3
```

A failed assertion exits with a nonzero code.

## Continuous Integration

`.github/workflows/main.yml` runs `bash scripts/test.sh` on every `push` and `pull_request`, using Python 3.12 on Ubuntu and Bash with pipefail. The workflow grants only `contents: read`.

For M2, one health response assertion was temporarily changed to an incorrect expected value. GitHub Actions recorded a failed run, and the correct `OK` expectation was restored. The failed run remains in the history; the final tests pass.

## GitOps deployment

Argo CD reads `argocd/application.yaml` and automatically deploys the manifests in
`k8s/` from the `main` branch to the `default` namespace. The Deployment uses the
image tagged with a full commit SHA. CI builds and publishes the image; Argo CD
applies the manifests and restores changes made directly in the cluster.

Create `app-secret` in the cluster before syncing; it is intentionally absent from Git:

```bash
kubectl create secret generic app-secret --from-literal=API_KEY='<your own value>'
kubectl apply -f argocd/application.yaml
kubectl -n argocd get application inf345-project
```

## Rollback

Argo CD deploys the `main` branch from the `k8s/` folder. To undo a bad image
version, revert the commit that changed `k8s/deployment.yaml` and push it:

```bash
git log --oneline -- k8s/deployment.yaml
git revert <image-bump-commit>
git push origin main
```

Argo CD then restores the previous image. `kubectl rollout undo` would be
overwritten by Argo CD's self-healing because Git would still specify the bad image.

## Infrastructure as code (M6)

The `infra/` directory describes this service as a Docker image, a network and
a container. The image is pinned to a full commit SHA in `infra/variables.tf`;
the container receives the same `PORT` value that Terraform publishes on the
host. Run the following from the repository root with Docker and Terraform
installed:

```bash
cd infra
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
curl "$(terraform output -raw healthz_url)"
terraform destroy
```

`infra/.terraform.lock.hcl` records the provider version and verified hashes.
Terraform state (`*.tfstate`) and downloaded providers (`.terraform/`) stay
local because state may contain secrets and machine-specific IDs. The
`Terraform` GitHub Actions workflow validates each change; on pull requests
or a manual run it also applies the service on an ephemeral runner, checks
`/healthz`, and destroys the resources.

`ansible/site.yml` prepares a local app directory and `PORT` configuration.
To demonstrate that repeating the playbook does not make another change:

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml --syntax-check
ansible-playbook -i ansible/inventory.ini ansible/site.yml
ansible-playbook -i ansible/inventory.ini ansible/site.yml
ansible-playbook -i ansible/inventory.ini ansible/site.yml --check --diff -e app_port=9090
```

The second real run should report `changed=0`. The `Ansible` workflow runs
both passes in GitHub Actions. To check the M6 infrastructure rubric, run
`python3 check_iac.py --path /path/to/inf345-project --tool terraform` using
`check_iac.py` from the [Week 11 lab](https://github.com/inf345/inf345-week11-lab).
