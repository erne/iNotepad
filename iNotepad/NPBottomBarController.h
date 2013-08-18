//
//  NPBottomBarController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPScopeBar.h"

@interface NPBottomBarController : NSViewController <NPScopebarDelegate>

// override view prop
@property (weak) IBOutlet NPScopeBar *view;

// NPScopeBar delegate
//@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
//@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

@end
