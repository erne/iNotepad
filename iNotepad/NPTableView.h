//
//  NPTableView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPTableView;

@protocol NPTableViewDelegate <NSTableViewDelegate>

@optional
- (void)deleteSelectionInTableView:(NPTableView *)tableView;
//- (void)doubleClickAtRow:(NSInteger)row column:(NSInteger)column;

@end

@interface NPTableView : NSTableView <NSTextFieldDelegate>

@property (weak, nonatomic) id<NPTableViewDelegate> delegate;
@property BOOL disableTabEditing;
//@property BOOL disableDoubleClickEditing;

// editing status
//@property BOOL editing;

@property (unsafe_unretained) IBOutlet NSView *nextTabView;
@property (unsafe_unretained) IBOutlet NSView *previousTabView;

// Restoration methods
- (NSString *)saveColumnsString;
- (void)setColumns:(NSString *)columnsSaveString;


@end
