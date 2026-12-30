#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static void (*orig_setPreferredFrameRateRange)(id, SEL, CAFrameRateRange);
static void (*orig_addToRunLoop)(id, SEL, NSRunLoop *, NSRunLoopMode);
static void (*orig_setFrameInterval)(id, SEL, NSInteger);
static void (*orig_setPreferredFramesPerSecond)(id, SEL, NSInteger);

static CAFrameRateRange Make120Range(void) {
    return CAFrameRateRangeMake(120.0f, 120.0f, 120.0f);
}

static void hooked_setPreferredFrameRateRange(id self, SEL _cmd, CAFrameRateRange range) {
    if (orig_setPreferredFrameRateRange) {
        orig_setPreferredFrameRateRange(self, _cmd, Make120Range());
    }
}

static void hooked_addToRunLoop(id self, SEL _cmd, NSRunLoop *runloop, NSRunLoopMode mode) {
    if (orig_addToRunLoop) {
        orig_addToRunLoop(self, _cmd, runloop, mode);
    }
    if ([self respondsToSelector:@selector(setPreferredFrameRateRange:)]) {
        ((void (*)(id, SEL, CAFrameRateRange))orig_setPreferredFrameRateRange)(
            self, @selector(setPreferredFrameRateRange:), Make120Range()
        );
    }
}

static void hooked_setFrameInterval(id self, SEL _cmd, NSInteger interval) {
    if (orig_setFrameInterval) {
        orig_setFrameInterval(self, _cmd, 1);
    }
}

static void hooked_setPreferredFramesPerSecond(id self, SEL _cmd, NSInteger fps) {
    if (orig_setPreferredFramesPerSecond) {
        orig_setPreferredFramesPerSecond(self, _cmd, 120);
    }
}

__attribute__((constructor))
static void InitForce120Hz(void) {
    Class displayLinkClass = objc_getClass("CADisplayLink");
    if (!displayLinkClass) return;

    Method mRange = class_getInstanceMethod(displayLinkClass, @selector(setPreferredFrameRateRange:));
    if (mRange) {
        orig_setPreferredFrameRateRange = (void *)method_getImplementation(mRange);
        method_setImplementation(mRange, (IMP)hooked_setPreferredFrameRateRange);
    }

    Method mRunLoop = class_getInstanceMethod(displayLinkClass, @selector(addToRunLoop:forMode:));
    if (mRunLoop) {
        orig_addToRunLoop = (void *)method_getImplementation(mRunLoop);
        method_setImplementation(mRunLoop, (IMP)hooked_addToRunLoop);
    }

    Method mInterval = class_getInstanceMethod(displayLinkClass, @selector(setFrameInterval:));
    if (mInterval) {
        orig_setFrameInterval = (void *)method_getImplementation(mInterval);
        method_setImplementation(mInterval, (IMP)hooked_setFrameInterval);
    }

    Method mFPS = class_getInstanceMethod(displayLinkClass, @selector(setPreferredFramesPerSecond:));
    if (mFPS) {
        orig_setPreferredFramesPerSecond = (void *)method_getImplementation(mFPS);
        method_setImplementation(mFPS, (IMP)hooked_setPreferredFramesPerSecond);
    }
}
