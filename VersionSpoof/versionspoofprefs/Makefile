TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = VersionSpoofPrefs

VersionSpoofPrefs_FILES = VSPRootListController.m
VersionSpoofPrefs_FRAMEWORKS = UIKit
VersionSpoofPrefs_PRIVATE_FRAMEWORKS = Preferences
VersionSpoofPrefs_INSTALL_PATH = /Library/PreferenceBundles
VersionSpoofPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
