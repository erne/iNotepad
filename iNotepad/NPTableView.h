//
//  NPTableView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPTableView : NSTableView <NSTextFieldDelegate>


@property BOOL disableTabEditing;

//@property IBOutlet NSView *nextTabView;
@property IBOutlet NSView *previousTabView;

// Restoration methods
- (NSString *)saveColumnsString;
- (void)setColumns:(NSString *)columnsSaveString;


@end
