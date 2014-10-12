//
//  NPTagsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPNotesArrayController;

@interface NPTagsArrayController : NSArrayController

@property (weak) IBOutlet NPNotesArrayController *notesArrayController;

@end
