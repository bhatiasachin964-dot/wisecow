# Wisecow on Kubernetes (AccuKnox practical assessment)

## Setup
1. This is a public fork of https://github.com/nyrahul/wisecow with the solution files added.
2. Push to `main`. The workflow builds and pushes `ghcr.io/<owner>/<repo>:<sha>`.
3. In GitHub, make the GHCR package public (or add an imagePullSecret).

## Cluster prerequisites
    helm repo add traefik https://traefik.github.io/charts
    helm repo add jetstack https://charts.jetstack.io
    helm repo update
    helm install traefik traefik/traefik -n traefik --create-namespace
    helm install cert-manager jetstack/cert-manager -n cert-manager --create-namespace --set crds.enabled=true

## Manual deploy
    sed "s|IMAGE_PLACEHOLDER|ghcr.io/<owner>/<repo>:<sha>|" k8s/deployment.yaml | kubectl apply -f -
    kubectl apply -f k8s/service.yaml -f k8s/certificate.yaml -f k8s/ingress.yaml

## Verify TLS (local cluster)
    kubectl -n traefik port-forward svc/traefik 8443:443
    curl -vk --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443/

## Continuous deployment
Add secret `KUBE_CONFIG` (`base64 -w0 kubeconfig`) and variable `DEPLOY_ENABLED=true`.
The cluster API must be reachable from GitHub-hosted runners (a local kind/minikube is not).
Use a kubeconfig limited to this app's namespace.

## Scripts (Problem Statement 2)
    bash scripts/system_health.sh
    python3 scripts/log_analyzer.py /var/log/nginx/access.log
