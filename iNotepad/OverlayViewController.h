//
//  OverlayViewController.h
//  OverlayMessage
//
//  Created by Erne on 24-05-16.
//  Copyright © 2016 Cool Runnings Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@class OverlayViewController;

@protocol OverlayMessenger <NSObject>

+ (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;

@end

@protocol OverlayViewControllerDelegate <NSObject>

- (BOOL)overlayViewControllerFadeIn:(OverlayViewController *)controller;
- (BOOL)overlayViewControllerFadeOut:(OverlayViewController *)controller;

@end

@interface OverlayViewController : NSViewController <OverlayMessenger>

extern NSString * const OveralyViewWillCompleteNotification;
extern NSString * const OveralyViewDidCompleteNotification;

@property (weak) IBOutlet NSTextField *messageLabel;

@property (weak) IBOutlet id<OverlayViewControllerDelegate> delegate;

+ (instancetype)sharedInstance;
+ (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;

@property (strong, nonatomic) NSImage *maskImage;
@property (strong, nonatomic) NSFont *messageFont;
@property (strong, nonatomic) NSColor *messageColor;
@property (readwrite, nonatomic) NSVisualEffectBlendingMode blendingMode;
@property (readwrite, nonatomic) NSVisualEffectState state;
@property (readwrite, nonatomic) NSTimeInterval duration;

- (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;

@end

NS_ASSUME_NONNULL_END
