# SideKick Images

The Linux images [SideKick](https://github.com/Weekendsuperhero-io/SideKick) runs, built here in the open and
published free to GitHub's container registry, `ghcr.io/weekendsuperhero-io`.

| Image | What it is | Built from |
|---|---|---|
| [`sidekick-gateway`](gateway/) | The network gateway in front of every job VM: Linux's firewall and a small name server | [`gateway/Containerfile`](gateway/Containerfile) |

## Sources and licences

The images are made of other people's software, much of it under the GPL. Each time an image is published, its
release here holds, beside it:

- `packages.txt`: every package in the image, with its version and licence;
- `<image>-sources.tar.gz`: each package's build recipe (APKBUILD and patches) at the aports commit Alpine built
  it from, and the upstream source the recipe names, checked against the recipe's sha512 sums.

[`scripts/collect-sources.sh`](scripts/collect-sources.sh) collects them, in the same workflow run that builds
and publishes the image.

## Using an image

SideKick pins each image by its digest, which each release names, so it runs exactly what was published:

```
ghcr.io/weekendsuperhero-io/sidekick-gateway@sha256:…
```

The files in this repository (the Containerfiles, the script and the workflows) are under the [MIT licence](LICENSE).
The software inside each image keeps its own licence, listed in that image's `packages.txt`.
