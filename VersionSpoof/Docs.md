# VersionSpoof — Docs

## How it works
| Process | Hook | Effect |
|---------|------|--------|
| `installd` | `-[MIBundle isMinimumOSVersion:applicableToOSVersion:error:]` (iOS 15), `_isMinimumOSVersion:…requiredOS:error:` (iOS 16+) | Runs Apple's check against the spoofed version. |
| `appstored` | `-[NSMutableURLRequest setValue:forHTTPHeaderField:]` | Rewrites `iOS/x.y` in the `buyProduct` User-Agent. |

## Settings
Stored in `/var/jb/var/mobile/Library/Preferences/com.thedoctorttv.versionspoof.plist` and read on every hook call, so changes apply instantly.

- **Enabled**: off = Apple's original behavior; the version field is greyed out.
- **Version**: `16`, `16.0` or `16.0.1`. Empty (the default) or invalid input means no spoofing.

## Design notes
- Prefs are written by the Settings page itself (0644) under `/var/jb`, because installd runs as `_installd` in a sandbox that can't read `/var/mobile/Library/Preferences`.
- Leave it off unless needed: while on, the App Store won't offer "last compatible version" downloads.
- Debug: `idevicesyslog | grep VersionSpoof`.

Hook targets from AppStoreTroller (Mineek) and forks.
