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

@interface NPSearchScopeBarController : NSViewController

// override view prop
@property (weak) IBOutlet NPScopeBar *view;

@property (weak) IBOutlet NSTextField *searchLabel;
@property (weak) IBOutlet NSMatrix *scopeMatrix;
@property (weak) IBOutlet NPCategoriesArrayController *categoriesController;

- (void)toggleWithCompletionHandler:(AnimationCompletionBlock)completionHandler;
- (void)updateSearchScopeBarForCategories:(NSArray *)categories;
- (BOOL)scopeBarHidden;

// NPSearchScope delegate
@property (weak) IBOutlet NSLayoutConstraint *scopeBarConstraint;
@property (weak) IBOutlet NSLayoutConstraint *attachedViewConstraint;

@end
