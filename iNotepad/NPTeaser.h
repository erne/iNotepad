//
//  NPTeaser.h
//  iNotepad
//
//  Created by Erne on 01-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPTeaser : NSWindowController


@property (weak) IBOutlet NSButton *primaryButton;
@property (weak) IBOutlet NSButton *secondaryButton;

- (IBAction)cancel:(id)sender;
- (IBAction)secondaryButtonAction:(id)sender;
- (IBAction)primaryButtonAction:(id)sender;

@end
