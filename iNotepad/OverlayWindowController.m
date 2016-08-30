//
//  OverlayWindowController.m
//  OverlayMessage
//
//  Created by Ernesto Giannotta on 29-05-16.
//  Copyright © 2016 Cool Runnings Software. All rights reserved.
//

#import "OverlayWindowController.h"

@interface OverlayWindowController () <OverlayMessenger>

//@property (strong, nonatomic) OverlayViewController *overlayViewController;

@property (strong, nonatomic) id observer;

@end

@implementation OverlayWindowController

+ (instancetype)sharedInstance
{
    static OverlayWindowController *_sharedInstance;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [[OverlayWindowController alloc] init];
    });
    
    return _sharedInstance;
    
}

+ (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message
{
    [[self sharedInstance] showInWindow:window
                            withMessage:message];
}

- (id)init
{
    self = [[OverlayWindowController alloc] initWithWindowNibName:@"OverlayWindow"];
    return self;
}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self.observer
                                                    name:OveralyViewDidCompleteNotification
                                                  object:self.contentViewController];
    
}

- (void)windowDidLoad {
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    self.window.backgroundColor = [NSColor clearColor];
    
    self.contentViewController = [[OverlayViewController alloc] init];
    [self overlayViewController].state = NSVisualEffectStateActive;
    
    self.observer = [[NSNotificationCenter defaultCenter] addObserverForName:OveralyViewDidCompleteNotification
                                                                      object:self.contentViewController
                                                                       queue:nil
                                                                  usingBlock:^(NSNotification * _Nonnull note) {
                                                                      // no pending calls, our view can be removed from the passed window view hierarchy
                                                                      [self close];
                                                                  }];
    
}

- (OverlayViewController *)overlayViewController
{
    return (OverlayViewController *)self.contentViewController;
}

- (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;
{
    
    // frame the message in the center of the passed window
    NSRect frame = self.window.frame;
    NSRect windowFrame = window.frame;
    frame.origin = NSMakePoint((windowFrame.size.width - frame.size.width) / 2, (windowFrame.size.height - frame.size.height) / 2);
    frame = [window convertRectToScreen:frame];
    [self.window setFrame:frame display:NO];
    
    [window addChildWindow:self.window ordered:NSWindowAbove];
    
    // animate the alpha value to full opacity
    [[self overlayViewController] showInWindow:self.window withMessage:message];
    
    if (!self.window.isVisible) {
        // our view is loose, add it on top of the passed window view hierarchy
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.window.alphaValue = 1.0;
            [self showWindow:nil];
        });
    }
    
}

- (void)setDuration:(NSTimeInterval)duration
{
    [[self overlayViewController] setDuration:duration];
}

- (NSTimeInterval)duration
{
    return [[self overlayViewController] duration];
}

- (void)setMaskImage:(NSImage *)maskImage
{
    [[self overlayViewController] setMaskImage:maskImage];
}

- (NSImage *)maskImage
{
    return [[self overlayViewController] maskImage];
}

- (void)setMessageFont:(NSFont *)messageFont
{
    [[self overlayViewController] setMessageFont:messageFont];
}

- (NSFont *)messageFont
{
    return [[self overlayViewController] messageFont];
}

- (void)setMessageColor:(NSColor *)messageColor
{
    [[self overlayViewController] setMessageColor:messageColor];
}

- (NSColor *)messageColor
{
    return [[self overlayViewController] messageColor];
}

- (void)setBlendingMode:(NSVisualEffectBlendingMode)blendingMode
{
    [[self overlayViewController] setBlendingMode:blendingMode];
}

- (NSVisualEffectBlendingMode)blendingMode
{
    return [[self overlayViewController] blendingMode];
}

@end
