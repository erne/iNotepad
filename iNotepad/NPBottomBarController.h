//
//  NPBottomBarController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPScopeBar.h"

/*!
 NSViewController subclass handling the bottom bar in the window.
 */
@interface NPBottomBarController : NSViewController <NPScopebarDelegate>

/*!
 Overridden view property to get a properly cast NPScopeBar object.
 */
@property (weak) IBOutlet NPScopeBar *view;

@property (weak) IBOutlet NSView *navigationBar;

// NPScopeBar delegate
// the scopebar will ask its delegate for these constraints to perform show/hide animations
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

@property (weak) IBOutlet NSBox *verticalDivider;
@property (weak) IBOutlet NSLayoutConstraint *navigationBarConstraint;

- (void)toggleNavigationBarAnimating:(BOOL)animate;
- (void)showNavigationBarAnimating:(BOOL)animate;
- (void)hideNavigationBarAnimating:(BOOL)animate;

// convenience methods
- (BOOL)isBarVisible;
- (void)showBarAnimating:(BOOL)animate;
- (void)hideBarAnimating:(BOOL)animate;
- (void)toggleBarAnimating:(BOOL)animate;

@end
