#!/usr/bin/env bash
# Deploys the app to Kubernetes. Jenkins calls this after pushing the image.
# Usage: ./deploy.sh <registry/image:tag>
set -euo pipefail

NAMESPACE="java-devops"
IMAGE="${1:?Usage: ./deploy.sh <registry/image:tag>}"

echo "Checking Kubernetes connection..."
kubectl cluster-info

echo "Applying namespace..."
kubectl apply -f k8s/namespace.yaml

echo "Applying deployment with image ${IMAGE}..."
sed "s|YOUR_DOCKERHUB_USERNAME/java-devops-app:1.0|${IMAGE}|g" k8s/deployment.yaml \
  | kubectl apply -f -

echo "Applying service..."
kubectl apply -f k8s/service.yaml

echo "Waiting for rollout..."
kubectl rollout status deployment/java-devops-app -n "$NAMESPACE" --timeout=300s

echo "Deployment complete."
kubectl get pods,svc -n "$NAMESPACE" -o wide
