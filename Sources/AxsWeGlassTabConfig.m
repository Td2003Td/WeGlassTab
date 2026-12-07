#import "AxsWeGlassTabConfig.h"
#import "AxsWeGlassTabPreferences.h"

@interface AxsWeGlassTabConfig ()
@property (atomic, copy) NSDictionary *snapshot;
@property (nonatomic, strong) dispatch_queue_t reloadQueue;
@end

static void axs_weglasstab_preferencesDidChange(CFNotificationCenterRef center, void *observer,
                                          CFStringRef name, const void *object, CFDictionaryRef info) {
    AxsWeGlassTabConfig *config = (__bridge AxsWeGlassTabConfig *)observer;
    dispatch_async(config.reloadQueue, ^{
        [config axs_weglasstab_reload];
    });
}

@implementation AxsWeGlassTabConfig

+ (instancetype)axs_weglasstab_shared {
    static AxsWeGlassTabConfig *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _reloadQueue = dispatch_queue_create("com.axs.weglasstab.preferences", DISPATCH_QUEUE_SERIAL);
        [self axs_weglasstab_reload];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
            (__bridge const void *)self, axs_weglasstab_preferencesDidChange,
            (__bridge CFStringRef)AxsWeGlassTabPreferencesChanged, NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        // Close the window between the first read and observer registration.
        dispatch_async(_reloadQueue, ^{ [self axs_weglasstab_reload]; });
    }
    return self;
}

- (void)axs_weglasstab_reload {
    self.snapshot = axs_weglasstab_readPreferences();
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:AxsWeGlassTabPreferencesChanged object:self];
    });
}

- (id)axs_weglasstab_valueForKey:(NSString *)key defaultValue:(id)defaultValue {
    return self.snapshot[key] ?: defaultValue;
}

- (BOOL)axs_weglasstab_isEnabled {
    id value = [self axs_weglasstab_valueForKey:@"enabled" defaultValue:@(YES)];
    return [value isKindOfClass:[NSNumber class]] ? [value boolValue] : YES;
}

- (void)dealloc {
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                            (__bridge const void *)self);
}

@end
