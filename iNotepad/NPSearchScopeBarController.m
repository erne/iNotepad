//
//  NPSearchScopeBarController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSearchScopeBarController.h"

#import "NPCategoriesArrayController.h"
#import "Category+Additions.h"

@interface NPSearchScopeBarController ()

@end

@implementation NPSearchScopeBarController

// override view prop
@dynamic view;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)toggleWithCompletionHandler:(AnimationCompletionBlock)completionHandler
{
    
    [self.view toggleWithCompletionHandler:completionHandler];
    
}

- (void)updateSearchScopeBarForCategories:(NSArray *)categories
{
    
 	if ([categories containsObject:self.categoriesController.allNotesCategory]) {
		// all notes have no other scope options
		if ([self.scopeMatrix numberOfColumns] > 1) {
			[self.scopeMatrix removeColumn:1];
			[self.scopeMatrix sizeToCells];
		}
		[self.scopeMatrix selectCellWithTag:0];
	} else {
		// add new button to matrix if needed
		if ([self.scopeMatrix numberOfColumns] < 2) {
			[self.scopeMatrix addColumn];
			[[self.scopeMatrix cellAtRow:0 column:1] setTag:0];
			[self.scopeMatrix sizeToCells];
		}
		// set the title to current category name and select it
        NSString *cellTitle;
        if (categories.count == 1) {
            id<CategoryProxy> category = categories[0];
            cellTitle = category.categoryName;
        } else {
            cellTitle = NSLocalizedString(@"Selected Categories", @"Selected Categories");
        }
		[[self.scopeMatrix cellWithTag:0] setTitle:cellTitle];
		[self.scopeMatrix selectCellWithTag:0];
	}
    
    // new property in 10.8 SDK should take care of this
    if (!self.scopeMatrix.autorecalculatesCellSize) {
        
        CGFloat cellWidth = 0;
        for (NSButtonCell *matrixCell in [self.scopeMatrix cells]) {
            // iterate matrix buttons to find the larger text
            NSAttributedString *cellString = [matrixCell attributedTitle];
            NSSize stringSize = [[cellString string] sizeWithAttributes:[cellString attributesAtIndex:0 effectiveRange:NULL]];
            CGFloat stringWidth = stringSize.width;
            if (stringWidth > cellWidth) {
                cellWidth = stringWidth;
            }
            
        }
        // add a margin of 32 pixels for each button
        [self.scopeMatrix setFrameSize:NSMakeSize(((cellWidth + 32) * [self.scopeMatrix numberOfColumns]), [self.scopeMatrix frame].size.height)];
        
        // some fine tuning performed by the ScopeBar class
        [self.view adjustView];

    }
	
	[self.scopeMatrix setNeedsDisplay:![self.view isHidden]];
   
}

- (BOOL)scopeBarHidden
{

    return [self.view isHidden];
    
}

#pragma mark - NPSearchScope delegate


- (void)viewDidLoad
{
    
    [self.view addDisposableItem:self.searchLabel];
    [self.scopeMatrix setPrototype:[self.scopeMatrix cellWithTag:1]];
    
}

// constraints hooks should be synthesized by properties

@end
