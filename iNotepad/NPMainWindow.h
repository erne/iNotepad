//
//  NPMainWindow.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@protocol NPMainWindowDelegate <NSWindowDelegate>

@optional
- (void)optionKeyChanged:(BOOL)pressed;

@end

@interface NPMainWindow : NSWindow {
    
    BOOL _optionKeyPressed;
    
}

@property (weak) id<NPMainWindowDelegate> delegate;
@property (unsafe_unretained, nonatomic) NSResponder *editingObject;

@end
