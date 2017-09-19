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
@property (strong) NPVibrantScopeBar *view;


@property (weak) IBOutlet NSTextField *proTeaserText;

/*!
 Hook to the view embedding navigation controls.
 */
@property (weak) IBOutlet NSView *navigationBar;

// NPScopeBar delegate
// the scopebar will ask its delegate for these constraints to perform show/hide animations
/*!
 Hook to the constraint managing the bottom position of the bottom bar.
 */
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
/*!
 Hook to the constraint managing the bottom position of the sibling attached view that needs to be updated in sync with the bottom bar.
 */
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

/*!
 Hook to the line used to divide the navigation bar from the rest of the bottom bar contents.
 */
@property (weak) IBOutlet NSBox *verticalDivider;
/*!
 Hook to the constraint managing the position of the navigation bar, it should be a leading or trailing constraint to the superview.
 */
@property (weak) IBOutlet NSLayoutConstraint *navigationBarConstraint;

/*!
 Public method to toggle the visibility of the navigation bar.
 */
- (void)toggleNavigationBarAnimating:(BOOL)animate;
/*!
 Public method to show the navigation bar.
 */
- (void)showNavigationBarAnimating:(BOOL)animate;
/*!
 Public method to hide the navigation bar.
 */
- (void)hideNavigationBarAnimating:(BOOL)animate;

// convenience methods
/*!
 Public convenience method to retrieve the visible status of the bottom bar.
 */
- (BOOL)isBarVisible;
/*!
 Public convenience method to show the bottom bar.
 */
- (void)showBarAnimating:(BOOL)animate;
/*!
 Public convenience method to hide the bottom bar.
 */
- (void)hideBarAnimating:(BOOL)animate;
/*!
 Public convenience method to toggle the visibility of the bottom bar.
 */
- (void)toggleBarAnimating:(BOOL)animate;

@end
