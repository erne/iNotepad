//
//  NPWelcomeWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 30-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWindowControllerDelegate.h"

@class NPGradientView;

//@protocol NPWelcomeWindowControllerDelegate <NSObject>
//
//- (void)windowDidClose:(NSWindowController *)controller;
//
//@end

@interface NPWelcomeWindowController : NSWindowController <NSWindowDelegate, NSTableViewDelegate> //, NPFileWatcherDelegate>

- (void)updateRecentsList;
- (void)openSelectedNoteFiles:(NSArray *)selectedDocuments;
- (void)showRecentNote:(NSDictionary *)recentDictionary;
- (void)removeRecentNote:(NSDictionary *)recentDictionary;

- (IBAction)showRecent:(id)sender;
- (IBAction)removeRecent:(id)sender;
- (IBAction)openSelection:(id)sender;

@property (weak) id<NPWindowControllerDelegate> delegate;

@property (strong) IBOutlet NSArrayController *recentsArrayController;
@property (weak) IBOutlet NPGradientView *gradientView;
@property (weak) IBOutlet NSTableView *RecentsTableView;
@property (weak) IBOutlet NSButton *fileNewButton;
@property (weak) IBOutlet NSButton *helpButton;

@end
