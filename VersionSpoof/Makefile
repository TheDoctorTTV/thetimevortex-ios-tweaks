TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = installd appstored

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VersionSpoof
VersionSpoof_FILES = Tweak.x
VersionSpoof_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += versionspoofprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
