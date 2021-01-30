//
//  NPSearchScopeBarController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPScopeBar.h"

/*!
 NSViewController subclass handling the search scope bar in the document's main window.
 */
@interface NPSearchScopeBarController : NSViewController <NPScopebarDelegate>

/*! 
 Overridden view property to get a properly cast NPScopeBar object.
 */
@property (strong) NPVibrantScopeBar *view;

/*!
 The label that describes the search.
 */
@property (weak) IBOutlet NSTextField *searchLabel;

/*!
 The matrix managing the search scope.
 */
@property (weak) IBOutlet NSMatrix *scopeMatrix;

/*!
 The segmented control managing the next/previous search feature.
 */
@property (weak) IBOutlet NSSegmentedControl *continueSearchSegmentedControl;

/*!
 The allNotesCategory object, needed to correctly update the scope matrix.
 */
@property (strong) id allNotesCategory;

/*!
 Public method, crucial for correct display of search scopebar matrix.
 */
- (void)updateSearchScopeBarForCategories:(NSArray *)categories;

/*!
 Public method to query the hidden status of the search scopebar.
 */
- (BOOL)scopeBarHidden;

/*!
 Public method to query the animating status of the search scopebar.
 */
- (BOOL)scopeBarAnimating;

// NPScopeBar delegate
// the scopebar will ask its delegate for these constraints to perform show/hide animations
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

- (void)updateConstraints;


@end
