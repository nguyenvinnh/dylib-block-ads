TARGET := iphone:clang:latest:14.0
ARCHS = arm64 arm64e

INSTALL_TARGET_PROCESSES = Chess SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = block-ads

block-ads_FILES = Tweak.x Logger.m
block-ads_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-variable -Wno-unused-function

include $(THEOS_MAKE_PATH)/tweak.mk
