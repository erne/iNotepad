//
//  NPFlashingView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFlashingView.h"

#import <QuartzCore/QuartzCore.h>

@interface NPFlashingView ()

@property (readwrite) BOOL flipping;
@property (readwrite, copy) NSImage *baseImage;
@property (readwrite, copy) id contextData;
@property (strong) NSViewAnimation *myAnimation;

@end

@implementation NPFlashingView


- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    if (self) {
        self.opacity = .75;
    }
    return self;
}

- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        self.opacity = .75;
    }
    return self;
}

- (void)setImage:(NSImage *)newImage
{
    
    if (!self.flipping) {
        self.baseImage = newImage;
    }
    
    [super setImage:newImage];
    
}

- (void)setFlipped:(BOOL)flipped
{
    
    if (!self.image) {
        return;
    }
    
    if (!self.baseImage) {
        self.baseImage = self.image;
    }
    
    self.flipping = YES;
    
    NSSize size = self.baseImage.size;
    NSImage *flippedImage = [[NSImage alloc] initWithSize:size];
    [flippedImage lockFocus];
    
    if (flipped) {
        NSAffineTransform *transform = [NSAffineTransform transform];
        [transform translateXBy:0 yBy:size.height];
        [transform scaleXBy:1 yBy:-1];
        [transform concat];
    }
    
    [self.baseImage drawAtPoint:NSZeroPoint
                       fromRect:NSMakeRect(0, 0, size.width, size.height)
                      operation:NSCompositeDestinationOver
                       fraction:1.0];
    
    [flippedImage unlockFocus];
    
    self.image = flippedImage;
    
    self.flipping = NO;
    
}

#pragma mark Animation Delegate

- (BOOL)animationShouldStart:(NSAnimation *)animation
{
	
	return YES;
	
}


- (void)animationDidEnd:(NSAnimation *)animation
{
	
	if ([self.delegate respondsToSelector:@selector(flashingViewAnimationDidEnd:context:)]) {
        [self.delegate flashingViewAnimationDidEnd:self
                                           context:self.contextData];
    }
    
}

- (void)flashWithCompletionHandler:(AnimationCompletionBlock)completionHandler
{
 
    BOOL hide = ([self isHidden] ? NO : YES);

    [self setAlphaValue:(hide ? .1 : self.opacity)];
    [self setHidden:hide];
    
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        
        CAMediaTimingFunction *timingFunction = (hide ? [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut] : [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseIn]);
        
        context.timingFunction = timingFunction;
        context.duration = .3;
        
        [self.animator setAlphaValue:(hide ? self.opacity : .1)];
        [self.animator setHidden:!hide];
        
    } completionHandler:^{
        
        if (completionHandler) {
            completionHandler();
        }
        
    }];
    
}

- (void)flashWithContext:(id)context
{
	
	// we don't use context currently
    self.contextData = context;
	
	if ([self.myAnimation isAnimating]) {
		// complete and stop animation in progress
		[self.myAnimation setCurrentProgress:1.0f];
		[self.myAnimation stopAnimation];
	}
    
    NSString *animationEffect;
    if (self.isHidden) {
        animationEffect = NSViewAnimationFadeOutEffect;
        [self setHidden:NO];
    } else {
        animationEffect = NSViewAnimationFadeInEffect;
        [self setHidden:YES];
    }
    
    //	NSArray *viewAnimations = [NSArray arrayWithObject:myDictionary];
    NSArray *viewAnimations = [NSArray arrayWithObject:[NSDictionary dictionaryWithObjectsAndKeys:self, NSViewAnimationTargetKey,
                                                        animationEffect, NSViewAnimationEffectKey , nil]];
    
	// create the animation
	self.myAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
	[self.myAnimation setDelegate:self];
	
	// add some attributes
	[self.myAnimation setDuration:0.3];
	[self.myAnimation setAnimationCurve:NSAnimationEaseIn];
	
    [self.myAnimation startAnimation];
	
}

@end
