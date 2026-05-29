# Optional: K8s manifests (alternative compute)

The reference solution uses App Service for `web` and `api`. If you want to do the AKS variant of phase 4 instead, use these manifests as a starting point.

```bash
kubectl create namespace bluleaf
kubectl apply -n bluleaf -f .
```

You'll need an AKS cluster (see Module 12 of the course) and ACR attached for image pulls.
