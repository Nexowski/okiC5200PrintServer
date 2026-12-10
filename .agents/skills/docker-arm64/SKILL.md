---
name: docker-arm64
description: Use for multi-platform Docker builds, architecture-specific dependency verification, image size work or packaging a RouterOS import archive.
---

# Docker Arm64

1. Confirm every build dependency for amd64 and arm64. Run the same tests on both target platforms and record whether each run used native execution or emulation.
2. For a deployable service image, build and load the single ARM64 variant before saving it. Set `IMAGE_TAG` and `ARCHIVE_PATH` to release-specific values and use the production Dockerfile target once it exists.
3. Inspect image metadata, checksum the archive and load it on a disposable Docker host for a second architecture check. Verify RouterOS import separately under the deployment approval rules.

```sh
docker buildx build --platform linux/arm64 --load -t "$IMAGE_TAG" .
docker image inspect --format '{{.Os}}/{{.Architecture}}' "$IMAGE_TAG"
docker image save -o "$ARCHIVE_PATH" "$IMAGE_TAG"
sha256sum "$ARCHIVE_PATH"
```

Acceptance requires passing runtime tests on both architectures and a checksummed single-platform Docker archive identifying itself as `linux/arm64`. Track USB footprint and peak resources once the production service exists.

[Docker multi-platform builds](https://docs.docker.com/build/building/multi-platform/) · [Docker save](https://docs.docker.com/reference/cli/docker/image/save/) · [MikroTik Container import](https://help.mikrotik.com/docs/spaces/ROS/pages/84901929/Container?src=breadcrumbs-parent)
