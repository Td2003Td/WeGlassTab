DEBUG = 0
FINALPACKAGE = 1

ARCHS = arm64 arm64e

# Share the SDK and deployment targets with the PreferenceBundle.
include AxsWeGlassTabBuild.mk
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AxsWeGlassTab
AxsWeGlassTab_FILES = $(wildcard Hooks/*.xm Sources/*.m)
AxsWeGlassTab_CFLAGS = -fobjc-arc -I./Headers -I./Sources
AxsWeGlassTab_FRAMEWORKS = UIKit Foundation CoreFoundation
AxsWeGlassTab_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk


