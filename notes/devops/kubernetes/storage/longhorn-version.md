---
title: Longhorn 版本
---

# Longhorn 版本

## v1.13

- [v1.13.0](https://github.com/longhorn/longhorn/releases/tag/v1.13.0) - 2026-09-29。安装或升级要求 Kubernetes 1.34+。
- V2 Data Engine 仅支持从满足前置条件的 v1.12.2 在线升级到 v1.13.0。从 v1.12.0、v1.12.1 或不满足在线升级条件的 v1.12.2 升级时，须先分离（detach）所有 V2 卷，并确认其副本已停止。[V2 升级说明](https://longhorn.io/docs/1.13.0/deploy/upgrade/v2-instance-upgrade/)

## v1.1

- 2020-10-18
- 试验性 [RWX](https://longhorn.io/docs/1.1.0/advanced-resources/rwx-workloads/)
  - 会启动 NFSv4 提供服务
- ARM64
- CSI Snapshotter
  - longhornio/csi-provisioner:v1.6.0
  - longhornio/csi-snapshotter:v2.1.1
  - CRD [kubernetes-csi/external-snapshotter/client/config/crd](https://github.com/kubernetes-csi/external-snapshotter/tree/master/client/config/crd)
  - Controller - [kubernetes-csi/external-snapshotter/deploy/kubernetes/snapshot-controller](https://github.com/kubernetes-csi/external-snapshotter/tree/master/deploy/kubernetes/snapshot-controller)
- Prometheus Metrics
- [Data Locality](https://longhorn.io/docs/1.1.0/high-availability/data-locality/)
- K8S v1.16+

```yaml
# k8s >= 1.17
kind: VolumeSnapshotClass
apiVersion: snapshot.storage.k8s.io/v1beta1
metadata:
  name: longhorn
driver: driver.longhorn.io
deletionPolicy: Delete
```
