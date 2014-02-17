//
//  NPMessagePopoverController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 09-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPMessagePopoverController : NSViewController

@property (weak) IBOutlet NSTextField *messageView;

- (void)showMessage:(NSString *)message
           fromView:(NSView *)view
            inFrame:(NSRect)frame;

@end
