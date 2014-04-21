//
//  NPPrintPanelAccessoryViewController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

/*!
 NSViewController subclass to handle the accessory view of the print panel.
 */
@interface NPPrintPanelAccessoryViewController : NSViewController <NSPrintPanelAccessorizing>

/*!
 The designated initializer, it takes the view to be printed as argument.
 */
- (id)initWithPrintView:(NSView *)aView;

/*!
 Public method to set the page numbering option.
 */
- (void)setPageNumbering:(BOOL)flag;

/*!
 Public method to get the page numbering option.
 */
- (BOOL)pageNumbering;

/*!
 Public method to set the page top and bottom margins to the same value.
 */
- (void)setTopBottomMargins:(CGFloat)value;

/*!
 Public method to get the value set for both the page top and bottom margins.
 */
- (CGFloat)TopBottomMargins;

/*!
 Public method to set the page left and right margins to the same value.
 */
- (void)setLeftRightMargins:(CGFloat)value;

/*!
 Public method to get the value set for both the page left and right margins.
 */
- (CGFloat)LeftRightMargins;

@end
