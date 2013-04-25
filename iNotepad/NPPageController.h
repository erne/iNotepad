//
//  NPPageController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPPageController : NSPageController <NSMenuDelegate, NSUserInterfaceValidations>

// public methods
- (id)selectedItem;
- (BOOL)canSelectPrevious;
- (BOOL)canSelectNext;
- (void)setUpMenuForItem:(NSToolbarItem *)toolItem;
- (void)clearHistory:(id)sender;

// interface handlers
- (NSInteger)numberOfItemsInHistoryMenu:(NSMenu *)menu;
- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel;

- (IBAction)navigate:(id)sender;

@end
