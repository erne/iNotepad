//
//  NPSharewareReminderWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPGradientView;
@class NPDocumentController;

@interface NPSharewareReminderWindowController : NSWindowController

@property (weak) IBOutlet NPGradientView *gradientView;

- (void)showWindow:(NPDocumentController *)controller;

- (IBAction)notYet:(id)sender;
- (IBAction)registerPane:(id)sender;
- (IBAction)buy:(id)sender;

@end
