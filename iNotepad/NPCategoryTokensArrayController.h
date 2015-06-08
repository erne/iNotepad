//
//  NPCategoryTokensArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPAddCategoryPopoverViewController.h"

@class NPNotesArrayController;

@interface NPCategoryTokensArrayController : NSArrayController <NSTokenFieldDelegate, NPAddCategoryPopoverViewControllerDelegate>

@property (weak) IBOutlet NPNotesArrayController *notesController;

- (IBAction)tagsAction:(id)sender;

@end

