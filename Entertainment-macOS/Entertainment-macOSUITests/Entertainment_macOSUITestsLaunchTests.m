//
//  Entertainment_macOSUITestsLaunchTests.m
//  Entertainment-macOSUITests
//
//  Created by 赢赢淡淡小奈尔 on 2026/5/1.
//

#import <XCTest/XCTest.h>

@interface Entertainment_macOSUITestsLaunchTests : XCTestCase

@end

@implementation Entertainment_macOSUITestsLaunchTests

+ (BOOL)runsForEachTargetApplicationUIConfiguration {
    return YES;
}

- (void)setUp {
    self.continueAfterFailure = NO;
}

- (void)testLaunch {
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];

    // Insert steps here to perform after app launch but before taking a screenshot,
    // such as logging into a test account or navigating somewhere in the app

    XCTAttachment *attachment = [XCTAttachment attachmentWithScreenshot:XCUIScreen.mainScreen.screenshot];
    attachment.name = @"Launch Screen";
    attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:attachment];
}

@end
