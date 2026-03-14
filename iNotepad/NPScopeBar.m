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
/*!
 This method will retrieve the requested layout constraint applied between the passed view and its the super view.
 @param view
 The view whose constraints we're interested to.
 @param withAttribute
 The constraint attribute we're interested to.
 */
- (NSLayoutConstraint *)superviewConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute;

/*!
 This method will retrieve the requested layout constraint applied to the passed view.
 @param view
 The view whose constraints we're interested to.
 @param withAttribute
 The constraint attribute we're interested to.
 */
- (NSLayoutConstraint *)ConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute;

/*!
 Private method to show the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
 */
- (void)showAnimating:(BOOL)animate;

/*!
 Private method to hide the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
*/
- (void)hideAnimating:(BOOL)animate;

/*!
 This method will apply the appropriate value to the constraint with passed attribute.
 @param attribute
 The constraint attribute we want to modify, could be top or bottom constraint.
 @param hide
 YES if we want to hide the scope bar, NO if we want to show it.
 @param animate
 YES if we want to animate the process.
 */
- (BOOL)applyConstraintForAttribute:(NSLayoutAttribute)attribute
                             hiding:(BOOL)hide
                          animating:(BOOL)animate;

/*!
 This method will be called whenever the scopebar animation will complete
 */
- (void)animationDidEnd;

/*!
 This method will try to remove as much disposable subview elements as needed to fit the scope bar size.
 */
- (void)shrinkView;

/*!
 This method will try to add as much disposable subview elements as fit the scope bar size.
 */
- (void)expandView;

/*!
 Returns the total width of all the visible subviews in the scope bar.
 */
- (NSUInteger)visibleSubviewsWidth;

/*!
 This flag will be YES if the scope bar should be hidden after the completion of the animation.
 */
@property BOOL shouldHide;

/*!
 This property will hold the computed minimum width required to display all the currently visible subviews.
 */
@property NSUInteger subviewsMinimumWidth;

/*!
 Used to keep track of how many subviews are currently hidden.
 */
@property NSUInteger hiddenCount;

/*!
 Used to hold the list of subviews that can be safely hidden, such as labels.
 */
@property NSMutableArray *disposableItems;

/*!
 Used to hold a dictionary with the hidden subviews identifier as keys and their previous widths as value.
 */
@property NSMutableDictionary *disposedItemsWidths;

/*!
 The animation that will hide/show the Scope bar.
 */
@property NSViewAnimation *scopebarAnimation;

/*!
 Flag signaling we got an animation in progress.
 */
@property BOOL animating;

/*!
 Some arbitrary data to be passed to the delegate once toggle has completed.
 */
@property (copy) id contextData;

/*!
 A block to be executed once toggle has completed.
 */
@property (copy, nonatomic) void(^completionBlock)(void);

@end

#define ITEMS_PADDING 8.0

@implementation NPScopeBar

- (id)initWithFrame:(NSRect)frameRect {
	if ((self = [super initWithFrame:frameRect])) {
        // default is a grey gradient
        if (@available(macOS 10.13, *)) {
            [self setStartingColor:[NSColor colorNamed:@"ScopebarStartingGrey"]];
            [self setEndingColor:[NSColor colorNamed:@"ScopebarEndingGrey"]];
            [self setBorderColor:[NSColor colorNamed:@"ScopebarBorderGrey"]];
        } else {
            // Fallback on earlier versions
            [self setStartingColor:[NSColor colorWithCalibratedWhite:0.75 alpha:1.0]];
            [self setEndingColor:[NSColor colorWithCalibratedWhite:0.90 alpha:1.0]];
            [self setBorderColor:[NSColor colorWithCalibratedWhite:0.69 alpha:1.0]];
        }
		self.angle = 90;
	}
	return self;
}


//- (void)dealloc {
//    NSLog(@"Goodbye scope");
//}

- (void)awakeFromNib
{
	
    [super awakeFromNib];
    
    // init the minimum width
	self.subviewsMinimumWidth = [self visibleSubviewsWidth];
	
    // start with the hidden state
    [self hideAnimating:NO];
    
    if ([self.delegate respondsToSelector:@selector(viewDidLoad)]) {
        // tell it to the delegate
        [self.delegate viewDidLoad];
    }
	
}

// broken for some unknown reason
- (BOOL)mouseDownCanMoveWindow
{
    return self.allowWindowDrag;
}

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
    if (self.startingColor) {
        if (self.endingColor == nil || [self.startingColor isEqual:self.endingColor]) {
            // Fill view with a standard background color
            [self.startingColor set];
            NSRectFillUsingOperation(self.bounds, NSCompositingOperationSourceOver); //(rect);
        } else {
            
            NSGraphicsContext *context = [NSGraphicsContext currentContext];
            [context saveGraphicsState];
            context.compositingOperation = NSCompositingOperationSourceOver;
 
            // Fill view with a top-down gradient
            // from startingColor to endingColor
            NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:self.startingColor endingColor:self.endingColor];
            [gradient drawInRect:[self bounds] angle:self.angle];
            
            [context restoreGraphicsState];
       }
    }
    
	
	// Draw Border
	NSRect lineRect = [self bounds];
    if (self.hideSlidingToBottom) {
        lineRect.origin.y = lineRect.origin.y + (lineRect.size.height - 1);
    }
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
	
    // try to optimize the resized bar
    [self adjustView];
    
    return;
	
}

#pragma mark - utility methods

- (void)animationDidEnd
{
    
    if (self.shouldHide) {
        // bar must be hidden after completing the animation
        [self setHidden:YES];
    }
    
    if ([self.delegate respondsToSelector:@selector(scopebarAnimationDidEnd:context:)]) {
        // tell it to the delegate
        [self.delegate scopebarAnimationDidEnd:self context:self.contextData];
    }
    
    if (self.completionBlock) {
        // execute the completion block
        self.completionBlock();
        self.completionBlock = nil;
    }
    
    // clean up
    self.scopebarAnimation = nil;
    
    self.contextData = nil;
    
    self.animating = NO;

}

- (NSLayoutConstraint *)superviewConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute
{
    
    // get the superview constraints
    NSArray *constraints = view.superview.constraints;
    for (NSLayoutConstraint *constraint in constraints) {
        if (constraint.firstItem == view) {
            // this constraint refers to the passed view
            if (constraint.firstAttribute == attribute) {
                // the attribute matches
                return constraint;
            }
        } else if (constraint.secondItem == view) {
            // this constraint refers to the passed view
            if (constraint.secondAttribute == attribute) {
                // the attribute matches
                return constraint;
            }
        }
    }
    
    return nil;
    
}

- (NSLayoutConstraint *)ConstraintForView:(NSView *)view withAttribute:(NSLayoutAttribute)attribute
{
    
    // get the view constraints
    NSArray *constraints = view.constraints;
    for (NSLayoutConstraint *constraint in constraints) {
        if (constraint.firstAttribute == attribute) {
            // the attribute matches
            return constraint;
        }
    }
    
    return nil;
    
}

- (void)showAnimating:(BOOL)animate
{
	
	if (![self isHidden]) {
        // we're already visible
		return;
	}
    
    if (self.isAnimating) {
        // abort when animation is in progress
        return;
    }
    
    // first try the constraint animation
    if ([self applyConstraintForAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)
                                   hiding:NO
                                animating:animate]) {
        
        // we're done
        return;
        
    }
	
    // resort to old frame method
    
    self.shouldHide = NO;
    
    // get the bar frame
	NSRect myFrame = self.frame;
    CGFloat offset = myFrame.size.height;
	if (self.hideSlidingToBottom) {
        // slide up from bottom, add the frame height to the origin
        if (self.isFlipped) {
            // subtract if flipped
            offset = -offset;
        }
	} else {
        // slide down from top, subtract the frame height to the origin
        if (!self.isFlipped) {
            // subtract if not flipped
            offset = -offset;
        }
	}
    
	myFrame.origin.y = myFrame.origin.y + offset;
    
	if (animate) {
        // set up an animation dictionary
		NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
		myDictionary[NSViewAnimationTargetKey] = self;
		// enlarge
		myDictionary[NSViewAnimationEndFrameKey] = [NSValue valueWithRect:myFrame];
		
        //set up an animations array
		NSArray *viewAnimations;
		
		if (self.attachedView) {
			
            // got an attached view to resize along with the bar, get its frame
			NSRect otherFrame = self.attachedView.frame;
            // subtract our height to its height
			otherFrame.size.height = otherFrame.size.height - myFrame.size.height - 1;
            
            if ((self.hideSlidingToBottom && !self.attachedView.isFlipped) ||
                (!self.hideSlidingToBottom && self.attachedView.isFlipped)) {
                // we're sliding up from the bottom and attached view is not flipped, so push up the attached view's origin or we're sliding down from the top and attached view is flipped, so push down the attached view's origin
                otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
            }
            
			// set up another animation dictionary
			NSMutableDictionary *otherDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
			[otherDictionary setObject:self.attachedView forKey:NSViewAnimationTargetKey];
			// shrink
			[otherDictionary setObject:[NSValue valueWithRect:otherFrame]
								forKey:NSViewAnimationEndFrameKey];
			
            // fill the animations array
			viewAnimations = @[myDictionary, otherDictionary];
			
		} else {
			// fill the animations array
			viewAnimations = @[myDictionary];
			
		}
        
		if ([self.scopebarAnimation isAnimating]) {
			[self.scopebarAnimation stopAnimation];
			while (self.scopebarAnimation) {
				// loop wait for animation to be destroyed
			}
		}
		
		// create the animation
		self.scopebarAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
		[self.scopebarAnimation setDelegate:self];
		
		// add some attributes
		[self.scopebarAnimation setDuration:0.25];
		[self.scopebarAnimation setAnimationCurve:NSAnimationEaseIn];
		
        // let's show the bar
		[self setHidden:NO];
		
        // set the animating flag
        self.animating = YES;
        
        // run the animation
		[self.scopebarAnimation startAnimation];
		
		
	} else {
		
		// no animation required
		if (self.attachedView) {
			
            // got an attached view to resize along with the bar, get its frame
			NSRect otherFrame = self.attachedView.frame;
            // subtract our height to its height
			otherFrame.size.height = otherFrame.size.height - myFrame.size.height - 1;
            
            if ((self.hideSlidingToBottom && !self.attachedView.isFlipped) ||
                (!self.hideSlidingToBottom && self.attachedView.isFlipped)) {
                // we're sliding up from the bottom and attached view is not flipped, so push up the attached view's origin or we're sliding down from the top and attached view is flipped, so push down the attached view's origin
                otherFrame.origin.y = otherFrame.origin.y + myFrame.size.height + 1;
            }
            
            // set the frame of the attached view
			[self.attachedView setFrame:otherFrame];
			[self.attachedView setNeedsDisplay:YES];
            
		}
		
        // set our frame
		[self setFrame:myFrame];
		[self setHidden:NO];
		[self setNeedsDisplay:YES];
		
	}
	
}

- (void)hideAnimating:(BOOL)animate
{
	
	if ([self isHidden]) {
        // we're hidden already
		return;
	}
    
    if (self.isAnimating) {
        // abort when animation is in progress
        return;
    }
    
    // first try the constraint animation
    if ([self applyConstraintForAttribute:(self.hideSlidingToBottom ? NSLayoutAttributeBottom : NSLayoutAttributeTop)
                                   hiding:YES
                                animating:animate]) {
        
        // we're done
        return;
        
    }
    
    // resort to old frame method
	
    // set the hide flag so bar will be hidden once the animation completes
    self.shouldHide = YES;
    
	NSRect myFrame = self.frame;
    CGFloat offset = myFrame.size.height;
	if (self.hideSlidingToBottom) {
        // slide down to bottom, subtract the frame height to the origin
        if (!self.isFlipped) {
            // subtract if not flipped
            offset = -offset;
        }
	} else {
        // slide up to top, add the frame height to the origin
        if (self.isFlipped) {
            // subtract if flipped
            offset = -offset;
        }
	}
    
	myFrame.origin.y = myFrame.origin.y + offset;
	
	if (animate) {
		NSMutableDictionary *myDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
		myDictionary[NSViewAnimationTargetKey] =self;
		// shrink
		myDictionary[NSViewAnimationEndFrameKey] =[NSValue valueWithRect:myFrame];
		
		NSArray *viewAnimations;
		
		if (self.attachedView) {
			
            // got an attached view to resize along with the bar, get its frame
			NSRect otherFrame = self.attachedView.frame;
            // add our height to its height
			otherFrame.size.height = otherFrame.size.height + myFrame.size.height + 1;
			
            if ((self.hideSlidingToBottom && !self.attachedView.isFlipped) ||
                (!self.hideSlidingToBottom && self.attachedView.isFlipped)) {
                // we're sliding down to the bottom and attached view is not flipped, so pull down the attached view's origin or we're sliding down from the top and attached view is flipped, so pull up the attached view's origin
                otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
            }
			
			// set up another animation dictionary
			NSMutableDictionary *otherDictionary = [NSMutableDictionary dictionaryWithCapacity:2];
			otherDictionary[NSViewAnimationTargetKey] = self.attachedView;
			// enlarge
			otherDictionary[NSViewAnimationEndFrameKey] = [NSValue valueWithRect:otherFrame];
			
            // fill the animations array
			viewAnimations = @[myDictionary, otherDictionary];
			
		} else {
			
            // fill the animations array
			viewAnimations = @[myDictionary];
			
		}
        
		if ([self.scopebarAnimation isAnimating]) {
			[self.scopebarAnimation stopAnimation];
			while (self.scopebarAnimation) {
				// loop wait for the delegate to do its job
			}
		}
		
		// create the animation
		self.scopebarAnimation = [[NSViewAnimation alloc] initWithViewAnimations:viewAnimations];
		[self.scopebarAnimation setDelegate:self];
		
		// add some attributes
		[self.scopebarAnimation setDuration:0.25];
		[self.scopebarAnimation setAnimationCurve:NSAnimationEaseIn];
		
        // set the animating flag
        self.animating = YES;
		
        // run the animation
		[self.scopebarAnimation startAnimation];
		
	} else {
        
		// no animation required
		if (self.attachedView) {
			
            // got an attached view to resize along with the bar, get its frame
			NSRect otherFrame = [self.attachedView frame];
            // add our height to its height
			otherFrame.size.height = otherFrame.size.height + myFrame.size.height + 1;
			
            if ((self.hideSlidingToBottom && !self.attachedView.isFlipped) ||
                (!self.hideSlidingToBottom && self.attachedView.isFlipped)) {
                // we're sliding down to the bottom and attached view is not flipped, so pull down the attached view's origin or we're sliding down from the top and attached view is flipped, so pull up the attached view's origin
                otherFrame.origin.y = otherFrame.origin.y - myFrame.size.height - 1;
            }
            
            // set the frame of the attached view
			[self.attachedView setFrame:otherFrame];
			[self.attachedView setNeedsDisplay:YES];
			
		}
		
        // set our frame
		[self setHidden:YES];
		[self setFrame:myFrame];
		[self setNeedsDisplay:YES];
		
	}
	
}

- (BOOL)applyConstraintForAttribute:(NSLayoutAttribute)attribute
                             hiding:(BOOL)hide
                          animating:(BOOL)animate
{
    
    // ScopeBar constraint
    NSLayoutConstraint *scopeBarConstraint;
    
    if ([self.delegate respondsToSelector:@selector(scopeBarConstraint)]) {
        // get it from the delegate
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
            // get it from the delegate
            attachedViewConstraint = self.delegate.attachedViewConstraint;
        } else {
            // try to find it ourselves
            if (self.attachedView) {
                attachedViewConstraint = [self superviewConstraintForView:self.attachedView
                                                            withAttribute:attribute];
            }
        }
        
        if (attachedViewConstraint || self.overlap) {
            // we're all set, let's go
            
            // the offset is the height of the scope bar
            CGFloat offset = self.bounds.size.height;
            if (hide) {
                // hiding means negative offset
                offset = -offset;
            }

            if (animate) {
                // animation required, perform it on group block
                [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
                    
                    // set the signal flag
                    self.animating = YES;
                    
                    if (!hide) {
                        // make the scope bar visible
                        [self setHidden:NO];
                    }
                    // tell the constraints animator to add the offset value to the constants
                    [scopeBarConstraint.animator setConstant:scopeBarConstraint.constant + offset];
                    if (self.overlap) {
                        [self setOverlappedViewOffset:offset];
                    } else {
                        [attachedViewConstraint.animator setConstant:attachedViewConstraint.constant + offset];
                    }
                    
                } completionHandler:^{
                    
                    if (hide) {
                        // time to hide the scope bar
                        [self setHidden:YES];
                    }
                    // we're done, tell it to the world
                    [self animationDidEnd];
                    
                }];
            } else {
                // no animation required, just set the appropriate values
                [self setHidden:hide];
                [scopeBarConstraint setConstant:scopeBarConstraint.constant + offset];
                if (self.overlap) {
                    [self setOverlappedViewOffset:offset];
                } else {
                    [attachedViewConstraint setConstant:attachedViewConstraint.constant + offset];
                }
            }
            

            // we're done!
            return YES;
            
        }
        
    }
    
    // attempt failed
    return NO;
    
}

- (void)setOverlappedViewOffset:(CGFloat)offset {
    // make sure we're dealing with a scroll view
    if (![self.attachedView isKindOfClass:[NSScrollView class]]) {
        return;
    }
    
    NSScrollView *scrollView = (NSScrollView *)self.attachedView;
    // WARNING - 10.10 only
    NSEdgeInsets contentInsets = scrollView.contentInsets;
    if (self.hideSlidingToBottom) {
        contentInsets.bottom += offset;
//        scrollView.scrollerInsets = contentInsets;
//        return;
    } else {
        contentInsets.top += offset;
//        if (offset > 0) {
//            NSPoint origin = scrollView.contentView.frame.origin;
//            origin.y += offset; // MAX(1, origin.y + offset);
//            [scrollView.contentView scrollToPoint:origin];
//        }
    }
    
//    if (!NSEdgeInsetsEqual(contentInsets, NSEdgeInsetsZero)) {
//        NSView *clipView = scrollView.contentView;
//        NSRect clipFrame = clipView.frame;
//        CGFloat topOffset = contentInsets.top;
//        if (scrollView.hasHorizontalRuler) {
//            topOffset += scrollView.horizontalRulerView.bounds.size.height;
//        }
//        clipFrame.origin.y += topOffset;
//        clipFrame.size.height -= topOffset;
//        [scrollView.contentView setFrame:clipFrame];
//    }
    
    [scrollView.animator setContentInsets: contentInsets];
    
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
	for (NSView *view in [self subviews]) {
		if ((barWidth < self.subviewsMinimumWidth) && [self.disposableItems containsObject:view]) {
			// we are short of space so get rid of disposable items
			if (![view isHidden]) {
				// we can hide this view
                
                // create a dictionary to hold the disposed items widths if needed
                if (!self.disposedItemsWidths) {
                    self.disposedItemsWidths = [NSMutableDictionary dictionaryWithCapacity:self.disposableItems.count];
                }
                
                // declare a var for width
                NSInteger width = NSWidth(view.bounds);
                
                // try to get the width constraint
                NSLayoutConstraint *widthConstraint = [self ConstraintForView:view
                                                                withAttribute:NSLayoutAttributeWidth];
                
                if (widthConstraint) {
                    width = widthConstraint.constant;  //NSWidth(view.bounds);
                }

                // add or update a proper dictionary entry
                self.disposedItemsWidths[view.identifier] = @(width);
                
                // animate the width to 0
                if (widthConstraint) {
                    [widthConstraint.animator setConstant:0];
                } else {
                    [view.animator setFrameSize:NSMakeSize(0, NSHeight(view.bounds))];
                }

                // update the required minimum width
				self.subviewsMinimumWidth = self.subviewsMinimumWidth - (width + ITEMS_PADDING);
                
                // hide the view
				[view setHidden:YES];
                
                // update count of hidden items
				self.hiddenCount++;
                
			}
		}
	}
	
}

- (void)expandView
{
	
	// we got room to spare
	NSUInteger count = self.disposableItems.count;
	for (NSInteger i = count; i > 0; i--) {
		NSView *disposableView = self.disposableItems[i - 1];
		if ([disposableView isHidden]) {
            // get the scope bar width
			NSUInteger barWidth = self.frame.size.width;
            // get the hidden view stored width
            NSInteger width = [self.disposedItemsWidths[disposableView.identifier] integerValue];
			if (barWidth > self.subviewsMinimumWidth + width + ITEMS_PADDING) {
				// we got room for this item
				for (NSView *view in [self subviews]) {
					if (view == disposableView) {
                        // update the required minimum width
						self.subviewsMinimumWidth = self.subviewsMinimumWidth + width + ITEMS_PADDING;
                        
                        // show the view
						[view setHidden:NO];
                        
                        // try to get the width constraint
                        NSLayoutConstraint *widthConstraint = [view.constraints objectAtIndex:0];
                        
                        // animate the view to stored previous width
                        if (widthConstraint) {
                            [widthConstraint.animator setConstant:width];
                        } else {
                            [view.animator setFrameSize:NSMakeSize(width, NSHeight(view.bounds))];
                        }
                        
                        // update count of hidden items
						self.hiddenCount--;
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
		
	// update the required minimum width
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

- (BOOL)isAnimating
{

    return self.animating;
    
}

- (void)hideAnimating:(BOOL)animate WithContext:(id)context
{
	
    self.contextData = context;
	
    [self hideAnimating:animate];
	
}

- (void)hideAnimating:(BOOL)animate withCompletionHandler:(void (^)(void))completionHandler
{
    
    self.completionBlock = completionHandler;
    
    [self hideAnimating:animate];
    
}

- (void)showAnimating:(BOOL)animate withContext:(id)context
{
	
    self.contextData = context;
	
    [self showAnimating:animate];
	
}

- (void)showAnimating:(BOOL)animate withCompletionHandler:(void (^)(void))completionHandler
{
    
    self.completionBlock = completionHandler;
    
    [self showAnimating:animate];
    
}

- (void)toggleAnimating:(BOOL)animate withContext:(id)context
{
	
    self.contextData = context;
	
	if ([self isHidden]) {
		[self showAnimating:animate];
	} else {
		[self hideAnimating:animate];
	}
	
}

- (void)toggleAnimating:(BOOL)animate withCompletionHandler:(void (^)(void))completionHandler
{
    
    self.completionBlock = completionHandler;
    
    if ([self isHidden]) {
		[self showAnimating:animate];
	} else {
		[self hideAnimating:animate];
	}
    
}

- (void)addDisposableItem:(id)item
{
	
    if (!item) {
        // item can't be nil
        return;
    }
    
	// keep a list of items that can be removed without much hassle
	if (!self.disposableItems) {
        // create the array if it doesn't exist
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
	
    // make sure to complete the animation
	[animation setCurrentProgress:1.0];

    // call the cleanup method
	[self animationDidEnd:animation];

}

- (void)animationDidEnd:(NSAnimation *)animation
{
    
    [self animationDidEnd];
	
}

#pragma mark actions

- (IBAction)toggle:(id)sender
{
	
	[self toggleAnimating:YES withContext:nil];
		
}

@end

@interface NPVibrantScopeBar ()

@property (strong, nonatomic) NSVisualEffectView *vibrantView;

@property (weak, nonatomic) NSView *observedView;
@property (readwrite, nonatomic) BOOL observingView;

@property (strong, nonatomic) id boundsObserver;
@property (strong, nonatomic) id frameObserver;
@property (strong, nonatomic) id visibilityObserver;

@end

@implementation NPVibrantScopeBar

- (id)initWithFrame:(NSRect)frameRect {
    if ((self = [super initWithFrame:frameRect])) {
        // default to nil background
        [self setStartingColor:nil];
        [self setEndingColor:nil];
        
        // default to overlap
        self.overlap = YES;
        
        // insert the vibrant view
        NSRect frame = self.bounds;
        // make room for a divider line
        frame.size.height -= 1;
        if (!self.hideSlidingToBottom) {
            frame.origin.y += 1;
        }
        self.vibrantView = [[NSVisualEffectView alloc] initWithFrame:frame];
        [self.vibrantView setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
        self.vibrantView.blendingMode = NSVisualEffectBlendingModeWithinWindow;
        self.wantsLayer = YES;
        [self addSubview:self.vibrantView positioned:NSWindowBelow relativeTo:nil];
        
        // defaults titlebar material
        self.material = NSVisualEffectMaterialTitlebar;
    }
    return self;
}

- (NSUInteger)visibleSubviewsWidth {
    
    // the super implementation will count also the vibrant view as a subview, account for this 
    return [super visibleSubviewsWidth] - self.vibrantView.frame.size.width;
    
}

- (void)cleanup {
    
    // this will remove observation
    self.attachedView = nil;
    // this will kill reference to self in the observation blocks
    self.boundsObserver = nil;
    self.frameObserver = nil;
    // just to be sure, get rid of the vibrant view
    self.vibrantView = nil;
    
}

- (void)setAttachedView:(NSView *)attachedView {
    // clear the observation slate
    [self removeObservation];

    // observe the scrolled clip view
    if ([attachedView isKindOfClass:[NSScrollView class]]) {
        self.observedView = [(NSScrollView *)attachedView contentView];
    }
    
    [super setAttachedView:attachedView];

}

- (void)removeObservation {
    if (self.observingView) {
        if (self.observedView) {
            [[NSNotificationCenter defaultCenter] removeObserver:self.boundsObserver
                                                            name:NSViewBoundsDidChangeNotification
                                                          object:self.observedView];
            [[NSNotificationCenter defaultCenter] removeObserver:self.frameObserver
                                                            name:NSViewFrameDidChangeNotification
                                                          object:self.observedView];
        }
        self.observingView = NO;
    }
}

- (void)addObservation {
    if (!self.observingView) {
        if (self.observedView) {
            self.boundsObserver = [[NSNotificationCenter defaultCenter] addObserverForName:NSViewBoundsDidChangeNotification
                                                                                    object:self.observedView
                                                                                     queue:nil
                                                                                usingBlock:^(NSNotification * _Nonnull note) {
                                                                                    [self.vibrantView setNeedsDisplay:YES];
                                                                                }];
            self.frameObserver = [[NSNotificationCenter defaultCenter] addObserverForName:NSViewFrameDidChangeNotification
                                                                                   object:self.observedView
                                                                                    queue:nil
                                                                               usingBlock:^(NSNotification * _Nonnull note) {
                                                                                   [self.vibrantView setNeedsDisplay:YES];
                                                                               }];
        }
        self.observingView = YES;
    }
}

- (BOOL)applyConstraintForAttribute:(NSLayoutAttribute)attribute
                             hiding:(BOOL)hide
                          animating:(BOOL)animate
{
    
    if (hide) {
        // disable observation when hidden
        [self removeObservation];
    } else {
        // enable observation when visible
        [self addObservation];
    }
    
    return [super applyConstraintForAttribute:attribute
                                       hiding:hide
                                    animating:animate];
    
}

- (void)setMaterial:(NSVisualEffectMaterial)material {
    self.vibrantView.material = material;
}

- (NSVisualEffectMaterial)material {
    return self.vibrantView.material;
}

@end
