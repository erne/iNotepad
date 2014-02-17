//
//  NPSearchScopeBarController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPScopeBar.h"

@class NPCategoriesArrayController;

@interface NPSearchScopeBarController : NSViewController <NPScopebarDelegate>

// override view prop
@property (weak) IBOutlet NPScopeBar *view;

@property (weak) IBOutlet NSTextField *searchLabel;
@property (weak) IBOutlet NSMatrix *scopeMatrix;
@property (weak) IBOutlet NSSegmentedControl *continueSearchSegmentedControl;
@property (weak) IBOutlet NPCategoriesArrayController *categoriesController;

- (void)updateSearchScopeBarForCategories:(NSArray *)categories;
- (BOOL)scopeBarHidden;
- (BOOL)scopeBarAnimating;

// NPScopeBar delegate
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

@end
