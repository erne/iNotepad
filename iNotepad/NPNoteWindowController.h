//
//  NPNoteWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPNoteDataProvider.h"
#import "NPTextView.h"

@class NPDocument;
@class NPNote;

@interface NPNoteWindowController : NSWindowController <NSWindowDelegate, NPNoteDataProvider, NPTextViewDelegate>

// the designated initializer
- (id)initWithNote:(NPNote *)note;

// returns our custom document controller
- (NPDocument *)document;

// the hook to the text view
@property (unsafe_unretained) IBOutlet NPTextView *noteTextView;

// the note item the window refers to
@property (strong, nonatomic) NPNote *noteItem;
//@property (strong, nonatomic) NSObjectController *noteController;
//@property (strong) IBOutlet NSObjectController *noteController;

//- (NPNote *)noteItem;

// required also by NoteDataProvider protocol
@property BOOL noteDirty;

// Actions
- (IBAction)deleteCurrentNote:(id)sender;
- (IBAction)showNoteInMainWindow:(id)sender;
- (IBAction)exportCurrentNote:(id)sender;
- (IBAction)setDefaultStyle:(id)sender;
- (IBAction)resizeText:(id)sender;

@end
