# thetimevortex-ios-tweaks

Rootless jailbreak tweaks for iOS 15+, built with [Theos](https://theos.dev).

| Tweak | What it does |
|-------|--------------|
| [VersionSpoof](VersionSpoof) | Install apps that require a newer iOS. |

## Build
```bash
cd VersionSpoof && make package FINALPACKAGE=1
```
Install the `.deb` from `packages/` with Sileo, Zebra or Filza.
