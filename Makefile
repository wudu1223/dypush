ARCHS = arm64 arm64e
TARGET = iphone:clang:15.0:15.0

TWEAK_NAME = DyPush
DyPush_FILES = Tweak.x
DyPush_CFLAGS = -fobjc-arc
DyPush_FRAMEWORKS = UIKit UserNotifications Foundation

include $(THEOS)/makefiles/common.mk
