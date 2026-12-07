#pragma once

#import <Foundation/Foundation.h>

@interface AxsWeGlassTabConfig : NSObject
+ (instancetype)axs_weglasstab_shared;
- (BOOL)axs_weglasstab_isEnabled;
- (id)axs_weglasstab_valueForKey:(NSString *)key defaultValue:(id)defaultValue;
- (void)axs_weglasstab_reload;
@end
