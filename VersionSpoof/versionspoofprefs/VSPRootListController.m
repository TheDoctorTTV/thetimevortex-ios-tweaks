#import <Foundation/Foundation.h>
#import <Preferences/PSSpecifier.h>
#import "VSPRootListController.h"

// Must match kPrefsPath in ../Tweak.x.
// We write this file ourselves instead of going through cfprefsd, because
// cfprefsd saves it as mobile-only (0600) and installd runs as _installd,
// so it couldn't read it. Writing it directly lets us make it 0644.
// It's under /var/jb because installd's sandbox can't read /var/mobile/Library/Preferences.
static NSString *const kPrefsPath = @"/var/jb/var/mobile/Library/Preferences/com.thedoctorttv.versionspoof.plist";

@implementation VSPRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *loaded = [self loadSpecifiersFromPlistName:@"Root" target:self];
        // Set the field's starting state before any cells exist (no reload needed yet).
        for (PSSpecifier *spec in loaded) {
            if ([spec.identifier isEqualToString:@"versionField"]) {
                [spec setProperty:@([self isSpoofingEnabled]) forKey:@"enabled"];
            }
        }
        _specifiers = loaded;
    }
    return _specifiers;
}

- (BOOL)isSpoofingEnabled {
    id value = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath][@"enabled"];
    return value ? [value boolValue] : YES;  // matches the switch's default
}

// Greys out (and blocks editing of) the version field while the switch is off.
// "enabled" here is the specifier property PSTableCell checks, not our pref key.
- (void)updateVersionFieldAnimated:(BOOL)animated {
    PSSpecifier *field = [self specifierForID:@"versionField"];
    if (!field) {
        return;
    }
    [field setProperty:@([self isSpoofingEnabled]) forKey:@"enabled"];
    [self reloadSpecifier:field animated:animated];
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    id value = prefs[specifier.properties[@"key"]];
    return value ?: specifier.properties[@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSMutableDictionary *prefs = [NSMutableDictionary dictionaryWithContentsOfFile:kPrefsPath] ?: [NSMutableDictionary dictionary];
    prefs[specifier.properties[@"key"]] = value;
    [prefs writeToFile:kPrefsPath atomically:YES];
    [[NSFileManager defaultManager] setAttributes:@{NSFilePosixPermissions: @0644}
                                     ofItemAtPath:kPrefsPath
                                            error:nil];

    if ([specifier.identifier isEqualToString:@"enabledSwitch"]) {
        [self.view endEditing:YES];  // drop the keyboard if the field was being edited
        [self updateVersionFieldAnimated:YES];
    }
}

@end
