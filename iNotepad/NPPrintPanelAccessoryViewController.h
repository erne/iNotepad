//
//  NPPrintPanelAccessoryViewController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPPrintPanelAccessoryViewController : NSViewController <NSPrintPanelAccessorizing>

- (id)initWithPrintView:(NSView *)aView;
- (void)setPageNumbering:(BOOL)flag;
- (BOOL)pageNumbering;
- (void)setTopBottomMargins:(CGFloat)value;
- (CGFloat)TopBottomMargins;
- (void)setLeftRightMargins:(CGFloat)value;
- (CGFloat)LeftRightMargins;

@end
