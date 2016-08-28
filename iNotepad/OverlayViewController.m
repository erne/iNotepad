//
//  OverlayViewController.m
//  OverlayMessage
//
//  Created by Erne on 24-05-16.
//  Copyright © 2016 Cool Runnings Software. All rights reserved.
//

#import "OverlayViewController.h"

@interface OverlayViewController ()

@property (readwrite, atomic) NSInteger callsCount;

@end

@implementation OverlayViewController

NSString * const OveralyViewWillCompleteNotification = @"OveralyViewWillCompleteNotification";
NSString * const OveralyViewDidCompleteNotification = @"OveralyViewDidCompleteNotification";

+ (instancetype)sharedInstance
{
    static OverlayViewController *_sharedInstance;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [[OverlayViewController alloc] init];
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
    self = [[OverlayViewController alloc] initWithNibName:@"OverlayView" bundle:nil];
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do view setup here.
    
    // get our view
    NSView *installedView = nil;
    
    // make sure to enable autoresizing translation to constraints for the view
    self.view.translatesAutoresizingMaskIntoConstraints = YES;
    
    //  support for pre-OS 10
    Class vibrantClass = NSClassFromString(@"NSVisualEffectView");
    if (vibrantClass) {
        
        // instantiate the vibrancy view
        NSVisualEffectView *vibrant = [[vibrantClass alloc] initWithFrame:self.view.bounds];
        // it is important here to disable autoresizing translation to constraints
        vibrant.translatesAutoresizingMaskIntoConstraints = NO;
        // within window blending requires layer
        [vibrant setWantsLayer:YES];
        [vibrant setBlendingMode:NSVisualEffectBlendingModeWithinWindow];
        // default image
        vibrant.maskImage = [NSImage imageNamed:@"RoundedRectangleBackground"];
        vibrant.state = NSVisualEffectStateActive;
        // the view to install
        installedView = vibrant;
        
    } else {
        
        // instantiate the image view
        NSImageView *backgroundImage = [[NSImageView alloc] initWithFrame:self.view.frame];
        // it is important here to disable autoresizing translation to constraints
        backgroundImage.translatesAutoresizingMaskIntoConstraints = NO;
        // image view settings
        backgroundImage.alphaValue = 0.85;
        backgroundImage.imageScaling = NSImageScaleAxesIndependently;
        // default image
        backgroundImage.image = [NSImage imageNamed:@"RoundedRectangleBackground"];
        // the view to install
        installedView = backgroundImage;
        
    }
    
    // install image view on the content view behind other subviews
    [self.view addSubview:installedView positioned:NSWindowBelow relativeTo:nil];
    
    // add constraints
    NSDictionary *views = @{@"installedView": installedView};
    // pin horizontal and vertical leadings to the superview
    NSArray *formatStrings = @[@"H:|[installedView]|",
                               @"V:|[installedView]|"];
    // build the constraints array
    NSArray *layoutConstraints = [[NSLayoutConstraint constraintsWithVisualFormat:formatStrings[0]
                                                                          options:0
                                                                          metrics:nil
                                                                            views:views]
                                  arrayByAddingObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:formatStrings[1]
                                                                                                        options:0
                                                                                                        metrics:nil
                                                                                                          views:views]];
    // activate the constraints
    [NSLayoutConstraint activateConstraints:layoutConstraints];
    
    // make sure to start with a transparent view
    self.view.alphaValue = 0.0;
    
    // default duration
    self.duration = 1.0;
    // add some nuance to the message text
    [self.messageLabel.cell setBackgroundStyle:NSBackgroundStyleRaised];
    
}

- (void)showInWindow:(NSWindow *)window
         withMessage:(NSString *)message;
{
    
    BOOL viewIsWindowContent = (self.view == window.contentView);
    
    if (!viewIsWindowContent) {
        // frame the message in the center of the passed window
        NSRect frame = self.view.frame;
        NSRect windowFrame = window.frame;
        frame.origin = NSMakePoint((windowFrame.size.width - frame.size.width) / 2, (windowFrame.size.height - frame.size.height) / 2);
        [self.view setFrame:frame];
    }
    
    // set the message text
    self.messageLabel.stringValue = message;
    
    if (self.callsCount == 0) {
        // no pending calls, start new task
        if (!viewIsWindowContent) {
            // our view is loose, add it on top of the passed window view hierarchy
            [window.contentView addSubview:self.view];
        }
        // increment the calls count var
        self.callsCount++;
    } else {
        // our view is already performing its task, increment the calls count var
        self. callsCount++;
    }
    
    // animate the alpha value to full opacity if the delegate allows for it
    if (!([self.delegate respondsToSelector:@selector(overlayViewControllerFadeIn:)] &&
          [self.delegate overlayViewControllerFadeIn:self])) {
        [self.view.animator setAlphaValue:1];
    }
    
    // wait until the set duration
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(self.duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self.callsCount == 1) {
            // task complete, animate the alpha value to full transparency if the delegate allows for it
            if (!([self.delegate respondsToSelector:@selector(overlayViewControllerFadeOut:)] &&
                  [self.delegate overlayViewControllerFadeOut:self])) {
                [self.view.animator setAlphaValue:0];
            }
            
            // decrement the calls count var
            self.callsCount--;
            
            // wait for the animation to complete, 0.25 seconds seems to suffice
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                if (self.callsCount == 0) {
                    // no pending calls, ready to complete our task
                    // notify listeners
                    [[NSNotificationCenter defaultCenter] postNotificationName:OveralyViewWillCompleteNotification object:self];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        if (!viewIsWindowContent) {
                            // our view can be removed from the passed window view hierarchy
                            [self.view removeFromSuperview];
                        }
                        // notify listeners
                        [[NSNotificationCenter defaultCenter] postNotificationName:OveralyViewDidCompleteNotification object:self];
                    });
                }
            });
            
        } else {
            // decrement the calls count var
            self.callsCount--;
        }
    });
    
}

- (void)setMaskImage:(NSImage *)maskImage
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, set its mask image
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        effectView.maskImage = maskImage;
    } else {
        // get the image view in our view subviews hierarchy and set its image
        NSImageView *imageView = (NSImageView *)view;
        imageView.image = maskImage;
    }
}

- (NSImage *)maskImage
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, return its mask image
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        return effectView.maskImage;
    } else {
        // get the image view in our view subviews hierarchy and return its image
        NSImageView *imageView = (NSImageView *)view;
        return imageView.image;
    }
}

- (void)setMessageFont:(NSFont *)messageFont
{
    self.messageLabel.font = messageFont;
}

- (NSFont *)messageFont
{
    return self.messageLabel.font;
}

- (void)setMessageColor:(NSColor *)messageColor
{
    self.messageLabel.textColor = messageColor;
}

- (NSColor *)messageColor
{
    return self.messageLabel.textColor;
}

- (void)setBlendingMode:(NSVisualEffectBlendingMode)blendingMode
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, set its blending mode
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        effectView.blendingMode = blendingMode;
    }
}

- (NSVisualEffectBlendingMode)blendingMode
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, return its blending mode
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        return effectView.blendingMode;
    }
    // return a default value
    return NSVisualEffectBlendingModeWithinWindow;
}

- (void)setState:(NSVisualEffectState)state
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, set its blending mode
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        effectView.state = state;
    }
}

- (NSVisualEffectState)state
{
    //  support for pre-OS 10
    NSView *view = self.view.subviews[0];
    if ([view isKindOfClass:[NSVisualEffectView class]]) {
        // got a Visual effect view, return its blending mode
        NSVisualEffectView *effectView = (NSVisualEffectView *)view;
        return effectView.state;
    }
    // return a default value
    return NSVisualEffectStateInactive;
}

@end
