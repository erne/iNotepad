//
//  NPFadingText.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFadingText.h"

@interface NPFadingText ()

@property (strong, nonatomic) id contextData;
@property (strong, nonatomic) NSViewAnimation *myAnimation;

@end

@implementation NPFadingText

- (void)toggleWithContext:(id)context
{
	
	if (self.contextData != context) {
		self.contextData = [context copy];
	}
	
	if ([self isHidden]) {
		[self setHidden:NO];
	} else {
		[self setHidden:YES];
	}
	
}

- (void)setHidden:(BOOL)flag
{
	
	if ([self.myAnimation isAnimating]) {
		// complete and stop animation in progress
		[self.myAnimation setCurrentProgress:1.0f];
		[self.myAnimation stopAnimation];
		self.myAnimation = nil;
	}
	
	if ([self isHidden] == flag) {
		// our state is already as wanted
		return;
	}
	
	NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
	[myDictionary setObject:self forKey:NSViewAnimationTargetKey];
	// we must be visible to perform the animation
	[super setHidden:NO];
    
	// fade
	[myDictionary setObject:(flag ? NSViewAnimationFadeOutEffect : NSViewAnimationFadeInEffect)
					 forKey:NSViewAnimationEffectKey];
	
	NSArray *viewAnimations = [NSArray arrayWithObject:myDictionary];
	
	// create the animation
	self.myAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
	[self.myAnimation setDelegate:self];
	
	// add some attributes
	[self.myAnimation setDuration:(flag ? 0.25 : 0.5)]; // disappear in half the time of appearance
	[self.myAnimation setAnimationCurve:NSAnimationEaseIn];
	
	// let's go
	[self.myAnimation startAnimation];
	
}

#pragma mark Animation Delegate

- (BOOL)animationShouldStart:(NSAnimation *)animation
{
	
	if (self.fadingTextDelegate) {
		if ([self.fadingTextDelegate respondsToSelector:@selector(fadingTextAnimationShouldStart:context:)]) {
			if ([self.fadingTextDelegate fadingTextAnimationShouldStart:self context:self.contextData]) {
				return YES;
			} else {
				self.contextData = nil;
				return NO;
			}
		}
	}
	
	return YES;
	
}


- (void)animationDidEnd:(NSAnimation *)animation
{
	
	if (self.fadingTextDelegate) {
		if ([self.fadingTextDelegate respondsToSelector:@selector(fadingTextAnimationDidEnd:context:)]) {
			[self.fadingTextDelegate fadingTextAnimationDidEnd:self context:self.contextData];
		}
	}
	
	// clean up
	self.myAnimation = nil;
	
	self.contextData = nil;
    
}

@end
