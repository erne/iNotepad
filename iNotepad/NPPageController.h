//
//  NPPageController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@protocol NPPageControllerDelegate <NSPageControllerDelegate>

@optional
- (BOOL)itemAvailable:(id)item;
- (NSString *)itemTitle:(id)item;

@end

@interface NPPageController : NSPageController <NSMenuDelegate, NSUserInterfaceValidations>

@property (assign) id<NPPageControllerDelegate> delegate;

// public methods
- (id)selectedItem;
- (BOOL)canSelectPrevious;
- (BOOL)canSelectNext;
- (void)setUpMenuForItem:(NSToolbarItem *)toolItem;
- (void)clearHistory:(id)sender;

// interface handlers
- (NSInteger)numberOfItemsInHistoryMenu:(NSMenu *)menu;
- (BOOL)menu:(NSMenu *)menu updateItem:(NSMenuItem *)item atIndex:(NSInteger)index shouldCancel:(BOOL)shouldCancel;
- (void)buildMenu:(NSMenu *)menu;

- (IBAction)navigate:(id)sender;

@end
