#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>
#import <substrate.h>

static UIBackgroundTaskIdentifier bgTaskId;

static void beginBgTask(UIApplication *app) {
    if (bgTaskId != UIBackgroundTaskInvalid) return;
    bgTaskId = [app beginBackgroundTaskWithExpirationHandler:^{
        [app endBackgroundTask:bgTaskId];
        bgTaskId = UIBackgroundTaskInvalid;
    }];
}

static void endBgTask(UIApplication *app) {
    if (bgTaskId != UIBackgroundTaskInvalid) {
        [app endBackgroundTask:bgTaskId];
        bgTaskId = UIBackgroundTaskInvalid;
    }
}

// 重点：如果抖音的 AppDelegate 不是这个类名，你要先用 class-dump 找到真实类名再替换
%hook AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(id)opt {
    %orig;
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    [center requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound | UNAuthorizationOptionBadge)
                          completionHandler:^(BOOL granted, NSError *err) {
        NSLog(@"[DyPush] notify auth: %d, err: %@", granted, err);
    }];
    return YES;
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))handler {
    %orig;
    beginBgTask(application);

    NSDictionary *aps = userInfo[@"aps"];
    NSString *title = aps[@"alert"][@"title"] ?: @"抖音消息";
    NSString *body  = aps[@"alert"][@"body"] ?: @"收到一条新消息";

    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
    content.title = title;
    content.body  = body;
    content.sound = [UNNotificationSound defaultSound];

    UNNotificationRequest *req = [UNNotificationRequest requestWithIdentifier:@"dypush_msg"
                                                                      content:content
                                                                      trigger:nil];
    [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:req
                                                               withCompletionHandler:nil];

    handler(UIBackgroundFetchResultNewData);
    endBgTask(application);
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    %orig;
    beginBgTask(application);
}

%end

__attribute__((constructor))
static void plugin_load() {
    NSLog(@"[DyPush] dylib loaded success");
}
