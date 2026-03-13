#!/usr/bin/env bash
# MinIO Operator : https://operatorhub.io/operator/minio-operator

# Download
type -t wget || exit
v=v${1:-0.29.0}
base=https://github.com/operator-framework/operator-lifecycle-manager/releases/download/$v
[[ -f crds.yaml ]] ||
    wget $base/crds.yaml ||
        exit 1
[[ -f olm.yaml ]] ||
    wget $base/olm.yaml ||
        exit 2
[[ -f minio-operator.yaml ]] ||
    wget https://operatorhub.io/install/minio-operator.yaml ||
        exit 3

# Install
type -t kubectl || exit
kubectl api-resources --api-group=operators.coreos.com --no-headers ||
    kubectl create -f crds.yaml &&
        kubectl apply -f olm.yaml &&
            kubectl apply -f minio-operator.yaml &&
                kubectl get csv -n operators
