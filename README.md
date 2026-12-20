# thetimevortex-ios-tweaks

Rootless jailbreak tweaks for iOS 15+, built with [Theos](https://theos.dev).

| Tweak | What it does |
|-------|--------------|
| [VersionSpoof](VersionSpoof) | Install apps that require a newer iOS. |

## Install
Add this source in Sileo or Zebra:
```
https://thedoctorttv.github.io/thetimevortex-ios-tweaks/
```

## Build
```bash
cd VersionSpoof && make package FINALPACKAGE=1
```
Install the `.deb` from `packages/` with Sileo, Zebra or Filza.

## Release
Bump `Version:` in a tweak's `control` and push to `main`. GitHub Actions builds new versions and publishes them to the source.
