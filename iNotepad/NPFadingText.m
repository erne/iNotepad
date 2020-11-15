//
//  NPFadingText.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFadingText.h"

@interface NPFadingText ()

/*!
 Store here the context data to be passed to the delegate calls.
 */
@property (copy, nonatomic) id<NSCopying> contextData;

/*!
 Our animation object.
 */
@property (strong, nonatomic) NSViewAnimation *fadingTextAnimation;

@property (nonatomic) BOOL toggling;

@end

@implementation NPFadingText

- (void)toggleWithContext:(id<NSCopying>)context
{
	
    // store copy of context into our property
    self.contextData = context;
	
	if ([self isHidden]) {
        // show
		[self setHidden:NO];
	} else {
        // hide
		[self setHidden:YES];
	}
	
}

- (void)setHidden:(BOOL)flag
{
	
    if (self.toggling) {
        [super setHidden:flag];
        return ;
    }
    
	if ([self.fadingTextAnimation isAnimating]) {
		// complete and stop animation in progress
		[self.fadingTextAnimation setCurrentProgress:1.0f];
		[self.fadingTextAnimation stopAnimation];
		self.fadingTextAnimation = nil;
        self.toggling = NO;
	}
	
	if ([self isHidden] == flag) {
		// our state is already as wanted
		return;
	}
	
	NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
	myDictionary[NSViewAnimationTargetKey] = self;
	// we must be visible to perform the animation
	[super setHidden:NO];
    
	// fade in or out
	myDictionary[NSViewAnimationEffectKey] = (flag ? NSViewAnimationFadeOutEffect : NSViewAnimationFadeInEffect);
	
    // create the animations array
	NSArray *viewAnimations = @[myDictionary];
	
	// create the animation object and store it into our var
	self.fadingTextAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
    // make ourselves the animation delegate
	[self.fadingTextAnimation setDelegate:self];
	
	// add some attributes
	[self.fadingTextAnimation setDuration:(flag ? 0.25 : 0.5)]; // disappear in half the time of appearance
	[self.fadingTextAnimation setAnimationCurve:NSAnimationEaseIn];
	
	// let's go
	[self.fadingTextAnimation startAnimation];
	
}

#pragma mark Animation Delegate

- (BOOL)animationShouldStart:(NSAnimation *)animation
{
    BOOL result = YES;
    
	if (self.fadingTextDelegate) {
        // got a delegate
		if ([self.fadingTextDelegate respondsToSelector:@selector(fadingTextAnimationShouldStart:context:)]) {
            // ask it what to do
			if ([self.fadingTextDelegate fadingTextAnimationShouldStart:self context:self.contextData]) {
                // allowed
                result = YES;
//                self.toggling = YES;
//				return YES;
			} else {
                // not allowed, make sure to clear our contextData variable
				self.contextData = nil;
                result = NO;
//				return NO;
			}
		}
	}

    self.toggling = result;
    return result;
	
}


- (void)animationDidEnd:(NSAnimation *)animation
{
	
	if (self.fadingTextDelegate) {
        // got a delegate
		if ([self.fadingTextDelegate respondsToSelector:@selector(fadingTextAnimationDidEnd:context:)]) {
            // tell it that animation has ended
			[self.fadingTextDelegate fadingTextAnimationDidEnd:self context:self.contextData];
		}
	}
	
	// clean up
	self.fadingTextAnimation = nil;
    self.toggling = NO;

	self.contextData = nil;
    
}

@end
