#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static void (*orig_setPreferredFramesPerSecond)(id, SEL, NSInteger);
static void (*orig_setPreferredFrameRateRange)(id, SEL, CAFrameRateRange);

static void hooked_setPreferredFramesPerSecond(id self, SEL _cmd, NSInteger fps) {
    if (orig_setPreferredFramesPerSecond) {
        orig_setPreferredFramesPerSecond(self, _cmd, 120);
    }
}

static void hooked_setPreferredFrameRateRange(id self, SEL _cmd, CAFrameRateRange range) {
    if (orig_setPreferredFrameRateRange) {
        CAFrameRateRange forced = CAFrameRateRangeMake(120.0f, 120.0f, 120.0f);
        orig_setPreferredFrameRateRange(self, _cmd, forced);
    }
}

__attribute__((constructor))
static void initForce120Hz(void) {
    Class cls = [CADisplayLink class];

    Method m1 = class_getInstanceMethod(cls, @selector(setPreferredFramesPerSecond:));
    if (m1) {
        orig_setPreferredFramesPerSecond = (void (*)(id, SEL, NSInteger))method_getImplementation(m1);
        method_setImplementation(m1, (IMP)hooked_setPreferredFramesPerSecond);
    }

    if (@available(iOS 15.0, *)) {
        Method m2 = class_getInstanceMethod(cls, @selector(setPreferredFrameRateRange:));
        if (m2) {
            orig_setPreferredFrameRateRange = (void (*)(id, SEL, CAFrameRateRange))method_getImplementation(m2);
            method_setImplementation(m2, (IMP)hooked_setPreferredFrameRateRange);
        }
    }
}
