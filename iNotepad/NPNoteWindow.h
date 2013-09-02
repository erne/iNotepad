//
//  NPNoteWindow.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPNoteWindow : NSWindow

@property (unsafe_unretained) IBOutlet NSTextView *noteText;

@end
