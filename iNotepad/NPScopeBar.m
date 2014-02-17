//
//  ScopeBar.m
//  Mac Notepad
//
//  Created by Ernesto Giannotta on 3-11-10.
//  Copyright 2010 Arti Sonanti. All rights reserved.
//

#import "NPScopeBar.h"

@interface NPScopeBar ()

// utility methods
- (NSLayoutConstraint *)superviewConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute;
- (BOOL)applyConstraintForAttribute:(NSLayoutAttribute)attribute
                             hiding:(BOOL)hide
                          animating:(BOOL)animate;
- (void)shrinkView;
- (void)expandView;
- (NSUInteger)visibleSubviewsWidth;

@property BOOL shouldHide;

@property NSUInteger subviewsMinimumWidth;
@property NSUInteger hiddenCount;
@property NSMutableArray *disposableItems;

@property NSViewAnimation *myAnimation;
@property BOOL animating;

@property (copy) id contextData;
@property (copy, nonatomic) AnimationCompletionBlock completionBlock;

@end

#define ITEMS_PADDING 8.0

@implementation NPScopeBar

- (id)initWithFrame:(NSRect)frameRect {
	if ((self = [super initWithFrame:frameRect])) {
		[self setStartingColor:[NSColor colorWithCalibratedWhite:0.75 alpha:1.0]];
		[self setEndingColor:[NSColor colorWithCalibratedWhite:0.90 alpha:1.0]];
		[self setBorderColor:[NSColor colorWithCalibratedWhite:0.69 alpha:1.0]];
		self.angle = 90;
	}
	return self;
}


- (void)dealloc {
	
}

- (void)awakeFromNib
{
	
    [super awakeFromNib];
    
	self.subviewsMinimumWidth = [self visibleSubviewsWidth];  //init minimum width
    
    if ([self.delegate respondsToSelector:@selector(viewDidLoad)]) {
        [self.delegate viewDidLoad];
    }
	
   [self hideAnimating:NO];
	
}

//- (BOOL)mouseDownCanMoveWindow
//{
//    return self.allowWindowDrag;
//}

- (void)drawRect:(NSRect)rect {
	if (self.endingColor == nil || [self.startingColor isEqual:self.endingColor]) {
		// Fill view with a standard background color
		[self.startingColor set];
		NSRectFill(rect);
	} else {
		// Fill view with a top-down gradient
		// from startingColor to endingColor
		NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:self.startingColor endingColor:self.endingColor];
		[gradient drawInRect:[self bounds] angle:self.angle];
	}
	
	// Draw Border
	NSRect lineRect = [self bounds];
	lineRect.size.height = 1.0;
	[self.borderColor set];
	NSRectFill(lineRect);
}

- (void)resizeSubviewsWithOldSize:(NSSize)oldSize
{
	
	[super resizeSubviewsWithOldSize:oldSize];
	
	if (!self.disposableItems || self.disposableItems.count == 0) {
		//  nothing to do
		return;
	}
	
    [self adjustView];
    
    return;
    
	NSUInteger barWidth = self.frame.size.width;
	if (oldSize.width > barWidth) {
		// check to see if we need to hide something
		if (barWidth < self.subviewsMinimumWidth) {
			if (self.hiddenCount < self.disposableItems.count) {
				// well something must be done
				[self shrinkView];
			}
		}
	} else if (oldSize.width < barWidth) {
		if (barWidth >= self.subviewsMinimumWidth) {
			if (self.hiddenCount > 0) {
				// well something must be done
				[self expandView];
			}
		}
	}
	
	
}

#pragma mark - utility methods
- (NSLayoutConstraint *)superviewConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute
{
    
    // try to find it ourselves
    NSArray *constraints = view.superview.constraints;
    for (NSLayoutConstraint *constraint in constraints) {
        if (constraint.firstItem == view) {
            if (constraint.firstAttribute == attribute) {
                return constraint;
            }
        } else if (constraint.secondItem == view) {
            if (constraint.secondAttribute == attribute) {
                return constraint;
            }
        }
    }
    
    return nil;
    
}

- (BOOL)applyConstraintForAttribute:(NSLayoutAttribute)attribute
                             hiding:(BOOL)hide
                          animating:(BOOL)animate
{
    
    // ScopeBar constraints
    NSLayoutConstraint *scopeBarConstraint;
    
    if ([self.delegate respondsToSelector:@selector(scopeBarConstraint)]) {
        scopeBarConstraint = self.delegate.scopeBarConstraint;
    } else {
        // try to find it ourselves
        scopeBarConstraint = [self superviewConstraintForView:self
                                                withAttribute:attribute];
    }
    
    if (scopeBarConstraint) {
        
        // attached view constraints
        NSLayoutConstraint *attachedViewConstraint;
        
        if ([self.delegate respondsToSelector:@selector(attachedViewConstraint)]) {
            attachedViewConstraint = self.delegate.attachedViewConstraint;
        } else {
            // try to find it ourselves
            if (self.attachedView) {
                attachedViewConstraint = [self superviewConstraintForView:self.attachedView
                                                            withAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)];
            }
        }
        
        if (attachedViewConstraint) {
            // we're all set, let's go
            
            CGFloat offset = self.bounds.size.height;
            if (hide) {
                offset = -offset;
            }
            
            if (animate) {
                [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
                    
                    self.animating = YES;
                    
                    if (!hide) {
                        [self setHidden:NO];
                    }
                    [scopeBarConstraint.animator setConstant:scopeBarConstraint.constant + offset];
                    [attachedViewConstraint.animator setConstant:attachedViewConstraint.constant + offset];
                    
                } completionHandler:^{
                    
                    if (hide) {
                        [self setHidden:YES];
                    }
                    [self animationDidEnd:nil];
                    
                }];
            } else {
                
                [self setHidden:hide];
                [scopeBarConstraint setConstant:scopeBarConstraint.constant + offset];
                [attachedViewConstraint setConstant:attachedViewConstraint.constant + offset];
                
            }
            
            // we're done!
            return YES;
            
        }
        
    }
    
    // attempt failed
    return NO;
    
}

- (NSUInteger)visibleSubviewsWidth
{
	
	// calculate the width of all visible items
	NSUInteger viewsWidth = ITEMS_PADDING;
	for (NSView *view in [self subviews]) {
		if (![view isHidden]) {
			NSRect viewFrame = [view frame];
			viewsWidth = viewsWidth + viewFrame.size.width + ITEMS_PADDING;
		}
	}
	
	return viewsWidth;
	
}

- (void)shrinkView
{
    
	// try to fit all items inside the bar
	NSUInteger barWidth = [self frame].size.width;
//	NSUInteger lastX = 0;
	for (NSView *view in [self subviews]) {
		if ((barWidth < self.subviewsMinimumWidth) && [self.disposableItems containsObject:view]) {
			// we are short of space so get rid of disposable items
			if (![view isHidden]) {
				// we can hide this view
				NSRect frame = [view frame];
//				lastX = frame.origin.x;
				self.subviewsMinimumWidth = self.subviewsMinimumWidth - (frame.size.width + ITEMS_PADDING);
				[view setHidden:YES];
				self.hiddenCount++;
			}
//		} else if (lastX > 0) {
//			if ([view autoresizingMask] & NSViewMaxXMargin) {
//				// need to relocate this item
//				NSRect newFrame = [view frame];
//				newFrame.origin.x = lastX;  // + ITEMS_PADDING;
//				[view setFrame:newFrame];
//				[view setNeedsDisplay:YES];
//				lastX = newFrame.origin.x + newFrame.size.width + ITEMS_PADDING;				
//			}
		}
	}
	
}

- (void)expandView
{
	
	// we got room to spare
//	NSUInteger lastX = 0;
	NSUInteger count = self.disposableItems.count;
	for (NSInteger i = count; i > 0; i--) {
		NSView *disposableView = self.disposableItems[i - 1];
		if ([disposableView isHidden]) {
			NSUInteger barWidth = self.frame.size.width;
			if (barWidth > self.subviewsMinimumWidth + disposableView.frame.size.width + ITEMS_PADDING) {
				// we got room for this item
				for (NSView *view in [self subviews]) {
					if (view == disposableView) {
						NSRect frame = view.frame;
//						lastX = frame.origin.x + frame.size.width + ITEMS_PADDING;
						self.subviewsMinimumWidth = self.subviewsMinimumWidth + frame.size.width + ITEMS_PADDING;
						[view setHidden:NO];
						self.hiddenCount--;
//					} else if (lastX > 0) {
//						if (view.autoresizingMask & NSViewMaxXMargin) {
//							NSRect frame = view.frame;
//							frame.origin.x = lastX;
//							[view setFrame:frame];
//							[view setNeedsDisplay:YES];
//							lastX = lastX + frame.size.width + ITEMS_PADDING;
//						}
					}
				}
				
			}
			break;
		}
	}
	
}

#pragma mark - public methods

- (void)adjustView
{
		
	self.subviewsMinimumWidth = [self visibleSubviewsWidth];

	NSUInteger barWidth = self.frame.size.width;
	// check to see if we need to hide something
	if (barWidth < self.subviewsMinimumWidth) {
		if (self.hiddenCount < self.disposableItems.count) {
			// well something must be done
			[self shrinkView];
		}
	} else {
		if (self.hiddenCount > 0) {
			// well something must be done
			[self expandView];
		}
	}
	
}

- (void)showAnimating:(BOOL)animate
{
	
	if (![self isHidden]) {
		return;
	}
    
    if ([self applyConstraintForAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)
                                   hiding:NO
                                animating:animate]) {
        
        // we're done
        return;
        
    }
    
//    // ScopeBar constraints
//    NSLayoutConstraint *scopeBarConstraint;
//
//    if ([self.delegate respondsToSelector:@selector(scopeBarConstraint)]) {
//        scopeBarConstraint = self.delegate.scopeBarConstraint;
//    } else {
//        // try to find it ourselves
//        scopeBarConstraint = [self superviewConstraintForView:self
//                                                   withAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)];
//    }
//    
//    if (scopeBarConstraint) {
//                
//        // attached view constraints
//        NSLayoutConstraint *attachedViewConstraint;
//        
//        if ([self.delegate respondsToSelector:@selector(attachedViewConstraint)]) {
//            attachedViewConstraint = self.delegate.attachedViewConstraint;
//        } else {
//            // try to find it ourselves
//            if (self.attachedView) {
//                attachedViewConstraint = [self superviewConstraintForView:self.attachedView
//                                                            withAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)];
//            }
//        }
//
//        if (attachedViewConstraint) {
//            CGFloat offset = self.bounds.size.height;
//            //        if (self.hideSlidingToBottom) {
//            //            offset = - offset;
//            //        }
//            if (animate) {
//                [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
//                    
//                    [self setHidden:NO];
//                    [scopeBarConstraint.animator setConstant:scopeBarConstraint.constant + offset];
//                    [attachedViewConstraint.animator setConstant:attachedViewConstraint.constant + offset];
//                    
//                } completionHandler:^{
//                    
//                    [self animationDidEnd:nil];
//                    
//                }];
//            } else {
//                
//                [self setHidden:NO];
//                [scopeBarConstraint setConstant:scopeBarConstraint.constant + offset];
//                [attachedViewConstraint setConstant:attachedViewConstraint.constant + offset];
//                
//            }
//            
//            // we're done!
//            return;
//
//        }
//        
//        
//    }
	
    // resort to old frame method

    self.shouldHide = NO;
    
	NSRect myFrame = self.frame;
	if (self.hideSlidingToBottom) {
		myFrame.origin.y = myFrame.origin.y + myFrame.size.height;
	} else {
		myFrame.origin.y = myFrame.origin.y - myFrame.size.height;
	}
//	if (myFrame.origin.y > 0) {
//		myFrame.origin.y = myFrame.origin.y - myFrame.size.height;
//	} else {
//		myFrame.origin.y = myFrame.origin.y + myFrame.size.height;
//	}
	
	if (animate) {
		NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
		myDictionary[NSViewAnimationTargetKey] = self;
		// enlarge
		myDictionary[NSViewAnimationEndFrameKey] = [NSValue valueWithRect:myFrame];
		
		NSArray *viewAnimations;
		
		if (self.attachedView) {
			
			NSRect otherFrame = self.attachedView.frame;
			otherFrame.size.height = otherFrame.size.height - myFrame.size.height - 1;

            if (self.hideSlidingToBottom && !self.isFlipped) {
                otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
            }
//			if (myFrame.origin.y <= 0) {
//				otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
//			}

			
			NSMutableDictionary *otherDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
			[otherDictionary setObject:self.attachedView forKey:NSViewAnimationTargetKey];
			// shrink
			[otherDictionary setObject:[NSValue valueWithRect:otherFrame]
								forKey:NSViewAnimationEndFrameKey];
			
			viewAnimations = @[myDictionary, otherDictionary];
			
		} else {
			
			viewAnimations = @[myDictionary];
			
		}

		if ([self.myAnimation isAnimating]) {
			[self.myAnimation stopAnimation];
			while (self.myAnimation) {
				// loop wait for animation to be destroyed
			}
		}
		
		// create the animation
		self.myAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
		[self.myAnimation setDelegate:self];
		
		// add some attributes
		[self.myAnimation setDuration:0.25];
		[self.myAnimation setAnimationCurve:NSAnimationEaseIn];
		
		[self setHidden:NO];
		
        self.animating = YES;
        
		[self.myAnimation startAnimation];
		
		
	} else {
		
		// no animation required
		if (self.attachedView) {
			
			NSRect otherFrame = [self.attachedView frame];
			otherFrame.size.height = otherFrame.size.height - myFrame.size.height - 1;

            
            if (self.hideSlidingToBottom && !self.isFlipped) {
                otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
            }
//            if (myFrame.origin.y <= 0) {
//				otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
//			}

			[self.attachedView setFrame:otherFrame];
			[self.attachedView setNeedsDisplay:YES];
									
		}
		
		[self setFrame:myFrame];
		[self setHidden:NO];
		[self setNeedsDisplay:YES];
		
	}
	
}

- (void)hideAnimating:(BOOL)animate
{
	
	if ([self isHidden]) {
		return;
	}
    
    if ([self applyConstraintForAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)
                                   hiding:YES
                                animating:animate]) {
        
        // we're done
        return;
        
    }
    
//    // ScopeBar constraints
//    NSLayoutConstraint *scopeBarConstraint;
//    
//    if ([self.delegate respondsToSelector:@selector(scopeBarConstraint)]) {
//        scopeBarConstraint = self.delegate.scopeBarConstraint;
//    } else {
//        // try to find it ourselves
//        scopeBarConstraint = [self superviewConstraintForView:self
//                                                withAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)];
//    }
//    
//    if (scopeBarConstraint) {
//        
//        // attached view constraints
//        NSLayoutConstraint *attachedViewConstraint;
//        
//        if ([self.delegate respondsToSelector:@selector(attachedViewConstraint)]) {
//            attachedViewConstraint = self.delegate.attachedViewConstraint;
//        } else {
//            // try to find it ourselves
//            if (self.attachedView) {
//                attachedViewConstraint = [self superviewConstraintForView:self.attachedView
//                                                            withAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)];
//            }
//        }
//
//        if (attachedViewConstraint) {
//            
//            CGFloat offset = self.bounds.size.height;
//            //        if (self.hideSlidingToBottom) {
//            //            offset = - offset;
//            //        }
//            if (animate) {
//                [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
//                    
//                    [scopeBarConstraint.animator setConstant:scopeBarConstraint.constant - offset];
//                    [attachedViewConstraint.animator setConstant:attachedViewConstraint.constant - offset];
//                    
//                } completionHandler:^{
//                    
//                    [self setHidden:YES];
//                    [self animationDidEnd:nil];
//                    
//                }];
//            } else {
//                
//                [scopeBarConstraint setConstant:scopeBarConstraint.constant - offset];
//                [attachedViewConstraint setConstant:attachedViewConstraint.constant - offset];
//                [self setHidden:YES];
//                
//            }
//            
//            // we're done!
//            return;
//
//        }
//        
//    }
    
    // resort to old frame method
	
    self.shouldHide = YES;

	NSRect myFrame = self.frame;
	if (self.hideSlidingToBottom) {
		myFrame.origin.y = myFrame.origin.y - myFrame.size.height;
	} else {
		myFrame.origin.y = myFrame.origin.y + myFrame.size.height;
	}
//	if (myFrame.origin.y > 0) {
//		myFrame.origin.y = myFrame.origin.y + myFrame.size.height;
//	} else {
//		myFrame.origin.y = myFrame.origin.y - myFrame.size.height;
//	}
	
	if (animate) {
		NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
		myDictionary[NSViewAnimationTargetKey] =self;
		// shrink
		myDictionary[NSViewAnimationEndFrameKey] =[NSValue valueWithRect:myFrame];
		
		NSArray *viewAnimations;
		
		if (self.attachedView) {
			
			NSRect otherFrame = self.attachedView.frame;
			otherFrame.size.height = otherFrame.size.height + myFrame.size.height + 1;
			
            if (self.hideSlidingToBottom && !self.isFlipped) {
                otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
            }
//			if (myFrame.origin.y <= 0) {
//				otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
//			}
			
			NSMutableDictionary *otherDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
			otherDictionary[NSViewAnimationTargetKey] = self.attachedView;
			// enlarge
			otherDictionary[NSViewAnimationEndFrameKey] = [NSValue valueWithRect:otherFrame];
			
			viewAnimations = @[myDictionary, otherDictionary];
			
		} else {
			
			viewAnimations = @[myDictionary];
			
		}
				
		if ([self.myAnimation isAnimating]) {
			[self.myAnimation stopAnimation];
			while (self.myAnimation) {
				// loop wait for the delegate to do its job
			}
		}
		
		// create the animation
		self.myAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
		[self.myAnimation setDelegate:self];
		
		// add some attributes
		[self.myAnimation setDuration:0.25];
		[self.myAnimation setAnimationCurve:NSAnimationEaseIn];
		
        self.animating = YES;
		
		[self.myAnimation startAnimation];
		
	} else {

		// no animation required
		if (self.attachedView) {
			
			NSRect otherFrame = [self.attachedView frame];
			otherFrame.size.height = otherFrame.size.height + myFrame.size.height + 1;

            if (self.hideSlidingToBottom && !self.isFlipped) {
                otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
            }
//			if (myFrame.origin.y <= 0) {
//				otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
//			}

			[self.attachedView setFrame:otherFrame];
			[self.attachedView setNeedsDisplay:YES];
			
		}
		
		[self setHidden:YES];
		[self setFrame:myFrame];
		[self setNeedsDisplay:YES];
		
	}
	
}

- (BOOL)isAnimating
{

    return self.animating;
    
}

- (void)toggleWithContext:(id)context
{
	
    self.contextData = context;
	
	if ([self isHidden]) {
		[self showAnimating:YES];
	} else {
		[self hideAnimating:YES];
	}
	
}

- (void)toggleWithCompletionHandler:(AnimationCompletionBlock)completionHandler
{
    
    self.completionBlock = completionHandler;
    
    if ([self isHidden]) {
		[self showAnimating:YES];
	} else {
		[self hideAnimating:YES];
	}
    
}

- (IBAction)toggle:(id)sender
{
	
	[self toggleWithContext:nil];
		
}

- (void)addDisposableItem:(id)item
{
	
	// keep a list of items that can be removed without much hassle
	if (!self.disposableItems) {
		self.disposableItems = [NSMutableArray arrayWithCapacity:1];
	}
	
	[self.disposableItems addObject:item];
	
}

- (void)removeDisposableItem:(id)item
{
	
    [self.disposableItems removeObject:item];
	
}

#pragma mark Animation Delegate

- (void)animationDidStop:(NSAnimation *)animation
{
	
	[animation setCurrentProgress:1.0];

	[self animationDidEnd:animation];

}

- (void)animationDidEnd:(NSAnimation *)animation
{

	if (self.shouldHide) {
		[self setHidden:YES];
	}	
	
    if ([self.delegate respondsToSelector:@selector(scopebarAnimationDidEnd:context:)]) {
        [self.delegate scopebarAnimationDidEnd:self context:self.contextData];
    }
	
    if (self.completionBlock) {
        self.completionBlock();
        self.completionBlock = nil;
    }
    
	// clean up
	self.myAnimation = nil;
	
	self.contextData = nil;
    
    self.animating = NO;
	
}

@end
