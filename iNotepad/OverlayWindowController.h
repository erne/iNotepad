//
//  OverlayWindowController.h
//  OverlayMessage
//
//  Created by Ernesto Giannotta on 29-05-16.
//  Copyright © 2016 Cool Runnings Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "OverlayViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface OverlayWindowController : NSWindowController <OverlayMessenger>

+ (instancetype)sharedInstance;
+ (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;

@property (strong, nonatomic) NSImage *maskImage;
@property (strong, nonatomic) NSFont *messageFont;
@property (strong, nonatomic) NSColor *messageColor;
@property (readwrite, nonatomic) NSVisualEffectBlendingMode blendingMode;
@property (readwrite, nonatomic) NSTimeInterval duration;

- (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;

@end

NS_ASSUME_NONNULL_END
