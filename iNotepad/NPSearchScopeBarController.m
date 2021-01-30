//
//  NPSearchScopeBarController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSearchScopeBarController.h"

#import "NPCategory+Additions.h"

@implementation NPSearchScopeBarController

// override view prop
@dynamic view;

- (void)updateConstraints
{
    if (@available(macOS 11.0, *)) {
        CGFloat top = self.view.window.contentView.safeAreaInsets.top;
        [self.scopeBarConstraint setConstant:self.scopeBarConstraint.constant + top];
        if (self.attachedViewConstraint) {
            [self.attachedViewConstraint setConstant:self.attachedViewConstraint.constant + top];
        }
    }
}

- (void)updateSearchScopeBarForCategories:(NSArray *)categories
{
    
    // get the matrix cell representing the All Notes search, it's tag is 1
    NSCell *allNotesCell = [self.scopeMatrix cellWithTag:1];
    // removed the represented object approach
//    if (!allNotesCell.representedObject) {
//        [allNotesCell setRepresentedObject:@[self.allNotesCategory]];
//    }
    
 	if ([categories containsObject:self.allNotesCategory]) {
		// all notes have no other scope options
        
        // remove second button to matrix if exists
		if ([self.scopeMatrix numberOfColumns] > 1) {
            // the matrix has more than 1 column, remove the one at index 1
			[self.scopeMatrix removeColumn:1];
            // adjust the size of the matrix
			[self.scopeMatrix sizeToCells];
		}
        
        // make sure to select the All Notes cell
		[self.scopeMatrix selectCell:allNotesCell];
        
	} else {
        // some category selected to filter the search
        
		// add second button to matrix if needed
		if ([self.scopeMatrix numberOfColumns] < 2) {
            // the matrix has less than 2 columns, add one
			[self.scopeMatrix addColumn];
            // set the selected categories cell tag to 0
			[[self.scopeMatrix cellAtRow:0 column:1] setTag:0];
		}
        
		// set the title to current category name and select it
        NSString *cellTitle, *cellTip;
        if (categories.count == 1) {
            NPCategory *category = categories[0];
            cellTitle = category.categoryName;
            cellTip = [NSString stringWithFormat:NSLocalizedString(@"Search in the notes of the “%@” category", @"Search  scope button tip"), category.categoryName];
        } else {
            // more than one category selected, use a localized placeholder
            cellTitle = NSLocalizedString(@"Selected Categories", @"Selected Categories");
            NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:categories.count];
            for (NPCategory *category in categories) {
                NSString *name = category.categoryName;
                if (name) {
                    [categoryNames addObject:name];
                }
            }
            cellTip = [NSString stringWithFormat:NSLocalizedString(@"Search in the notes of the “%@” categories", @"Search  multiple scope button tip"), [categoryNames componentsJoinedByString:@", "]];
        }
        // get the matrix cell representing the selected categories
        NSCell *cell = [self.scopeMatrix cellWithTag:0];
        // removed the represented object approach
//        [cell setRepresentedObject:categories];
        
        // set the appropriate cell title
		[cell setTitle:cellTitle];

        // set the appropriate cell tip
		[self.scopeMatrix setToolTip:cellTip forCell:cell];

        // adjust the size of the matrix
        [self.scopeMatrix sizeToCells];
        
        // make sure to select the selected categories cell
		[self.scopeMatrix selectCell:cell];
        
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

        [self.scopeMatrix setNeedsDisplay:![self.view isHidden]];
        
    }
    
    [self.view setNeedsDisplay:YES];
   
}

- (BOOL)scopeBarHidden
{

    return [self.view isHidden];
    
}

- (BOOL)scopeBarAnimating
{

    return [self.view isAnimating];
    
}

#pragma mark - NPScopebarDelegate delegate


- (void)viewDidLoad
{
    
//    self.view.overlap = YES;
    
    // tell the scopebar that we can rid of the label if room is needed
    [self.view addDisposableItem:self.searchLabel];
    // tell the scopebar which matrix cell must be used as prototype when creating new cells
    [self.scopeMatrix setPrototype:[self.scopeMatrix cellWithTag:1]];
    
}

// constraints hooks should be synthesized by properties

@end
