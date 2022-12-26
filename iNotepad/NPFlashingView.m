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

/*!
 Flag to signal we're working to flip the image.
 */
@property (readwrite) BOOL flipping;

/*!
 Store here the original image.
 */
@property (readwrite, copy) NSImage *baseImage;

/*!
 Store here the context data to be passed to the delegate calls.
 */
@property (readwrite, copy) id contextData;

/*!
 Our animation object.
 */
@property (strong) NSViewAnimation *myAnimation;

@end

@implementation NPFlashingView


- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    if (self) {
        // default an opacity of .75
        self.opacity = .75;
    }
    return self;
}

- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        // default an opacity of .75
        self.opacity = .75;
    }
    return self;
}

// override the setImage method of NSImageView
- (void)setImage:(NSImage *)newImage
{
    
    if (!self.flipping) {
        // we're not flipping, so store this as the original image to work with
        self.baseImage = newImage;
    }
    
    // set the image to be shown
    [super setImage:newImage];
    
}

- (void)setFlipped:(BOOL)flipped
{
    
    if (!self.image) {
        // no image to play with
        return;
    }
    
    if (!self.baseImage) {
        // make sure we have an image stored as original
        self.baseImage = self.image;
    }
    
    // set the signal flag
    self.flipping = YES;
    
    // work with our base image
    
    // get the image size
    NSSize size = self.baseImage.size;
    
    // init an empty image of that size
    NSImage *flippedImage = [[NSImage alloc] initWithSize:size];
    
    // draw into it
    @try {
        [flippedImage lockFocus];
        
        if (flipped) {
            // we want to flip it, build the appropriate transform
            NSAffineTransform *transform = [NSAffineTransform transform];
            [transform translateXBy:0 yBy:size.height];
            [transform scaleXBy:1 yBy:-1];
            
            // add the transform to the graphic context
            [transform concat];
        }
        
        // draw the base image into the graphic context, that is our flipped image
        [self.baseImage drawAtPoint:NSZeroPoint
                           fromRect:NSMakeRect(0, 0, size.width, size.height)
                          operation:NSCompositingOperationDestinationOver
                           fraction:1.0];
        
        // drawing done, reset the graphic context
        [flippedImage unlockFocus];
        
        // set the image to be displayed
        self.image = flippedImage;

    }
    @catch (NSException *exception) {
        
        NSLog(@"setFlipped failed with exception: %@, %@", exception.name, exception.reason);
        
    }
    @finally {
        
        // clear the signal flag
        self.flipping = NO;

    }
    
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

- (void)flashWithCompletionHandler:(void(^)(void))completionHandler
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
