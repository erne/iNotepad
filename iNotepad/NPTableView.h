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

// Restoration methods
- (NSString *)saveColumnsString;
- (void)setColumns:(NSString *)columnsSaveString;


@end
