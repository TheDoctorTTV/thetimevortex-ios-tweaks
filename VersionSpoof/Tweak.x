#import <Foundation/Foundation.h>

// Written by the Settings page (versionspoofprefs/VSPRootListController.m).
// Read fresh on every hook call, so changes apply without restarting anything.
// Lives under the jailbreak root (/var/jb) because installd's sandbox blocks
// reading /var/mobile/Library/Preferences, while the jailbreak lets every
// process read /var/jb (that's how tweaks get loaded at all).
static NSString *const kPrefsPath = @"/var/jb/var/mobile/Library/Preferences/com.thedoctorttv.versionspoof.plist";

// Returns the version to pretend to be, or nil when spoofing is off
// (disabled in Settings, version left empty, or not a valid number like 16 / 16.0 / 16.0.1).
static NSString *spoofedVersion(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    if (!prefs && [[NSFileManager defaultManager] fileExistsAtPath:kPrefsPath]) {
        NSLog(@"[VersionSpoof] prefs file exists but can't be read; spoofing off");
    }

    id enabled = prefs[@"enabled"];
    if (enabled && ![enabled boolValue]) {
        return nil;
    }

    NSString *version = prefs[@"version"];
    if (![version isKindOfClass:[NSString class]] || version.length == 0) {
        return nil;  // no version set
    }
    if ([version rangeOfString:@"^[0-9]+(\\.[0-9]+){0,2}$" options:NSRegularExpressionSearch].location == NSNotFound) {
        NSLog(@"[VersionSpoof] ignoring invalid version \"%@\"", version);
        return nil;
    }
    return version;
}

@interface MIBundle : NSObject
- (BOOL)isWatchApp;
@end

// installd: decides whether a bundle's MinimumOSVersion fits this device.
// We keep Apple's check but swap the "current OS" argument for our fake one.
// The method name differs by iOS version, so both are hooked; Logos skips
// whichever one doesn't exist on the running OS.
%group installdHooks
%hook MIBundle
// iOS 15
- (BOOL)isMinimumOSVersion:(id)minimum
     applicableToOSVersion:(id)current
                     error:(id *)error {
    NSString *fake = spoofedVersion();
    if (!fake || [self isWatchApp]) {
        return %orig;  // off, or a watch app (watchOS versions are a different scale)
    }
    NSLog(@"[VersionSpoof] installd: min %@, real %@ -> %@", minimum, current, fake);
    return %orig(minimum, fake, error);
}

// iOS 16+
- (BOOL)_isMinimumOSVersion:(id)minimum
      applicableToOSVersion:(id)current
                 requiredOS:(unsigned long long)requiredOS
                      error:(id *)error {
    NSString *fake = spoofedVersion();
    if (!fake || [self isWatchApp]) {
        return %orig;
    }
    NSLog(@"[VersionSpoof] installd: min %@, real %@ -> %@", minimum, current, fake);
    return %orig(minimum, fake, requiredOS, error);
}
%end
%end

// appstored: the App Store sends the device's iOS version in the User-Agent
// when buying/downloading. Rewrite it so the store doesn't refuse the app.
%group appstoredHooks
%hook NSMutableURLRequest
- (void)setValue:(NSString *)value forHTTPHeaderField:(NSString *)field {
    if ([field isEqualToString:@"User-Agent"] &&
        [self.URL.absoluteString containsString:@"WebObjects/MZBuy.woa/wa/buyProduct"]) {
        NSString *fake = spoofedVersion();
        if (fake) {
            NSString *replacement = [NSString stringWithFormat:@"iOS/%@ ", fake];
            value = [value stringByReplacingOccurrencesOfString:@"iOS/.*? "
                                                     withString:replacement
                                                        options:NSRegularExpressionSearch
                                                          range:NSMakeRange(0, value.length)];
        }
    }
    %orig(value, field);
}
%end
%end

%ctor {
    NSString *process = [NSProcessInfo processInfo].processName;
    if ([process isEqualToString:@"installd"]) {
        %init(installdHooks);
    } else if ([process isEqualToString:@"appstored"]) {
        %init(appstoredHooks);
    }
}
