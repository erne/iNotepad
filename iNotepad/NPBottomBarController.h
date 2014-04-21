//
//  NPBottomBarController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPScopeBar.h"

/*!
 NSViewController subclass handling the bottom bar in the document's main window.
 */
@interface NPBottomBarController : NSViewController <NPScopebarDelegate>

/*!
 Overridden view property to get a properly cast NPScopeBar object.
 */
@property (weak) IBOutlet NPScopeBar *view;

// NPScopeBar delegate
// the scopebar will ask its delegate for these constraints to perform show/hide animations
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

@end
