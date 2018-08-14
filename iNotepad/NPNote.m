//
//  NPNote.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPNote.h"
#import "NPNote+Additions.h"

//static void* const KVO_CONTEXT_NOTE_STYLES_CHANGED = (void *)@"KVO_CONTEXT_NOTE_STYLES_CHANGED";

@implementation NPNote

@dynamic label;
@dynamic lastImportFlag;
@dynamic noteCreated;
@dynamic noteModified;
@dynamic noteName;
@dynamic noteStyles;
@dynamic noteText;
@dynamic noteTitle;
@dynamic omitFlag;
@dynamic selectedRangeString;
@dynamic selFlag;
@dynamic trashFlag;
@dynamic windowFrameString;
@dynamic windowRulerVisible;
@dynamic windowTagsVisible;
@dynamic categories;

// erne additions - transient properties
@synthesize selectedRange = _selectedRange;
@synthesize windowFrame = _windowFrame;
@synthesize textStorage = _textStorage;
@synthesize undoManager = _undoManager;

- (id)initWithEntity:(NSEntityDescription *)entity insertIntoManagedObjectContext:(NSManagedObjectContext *)context
{
    
    self = [super initWithEntity:entity insertIntoManagedObjectContext:context];
    if (self) {
        // make sure our brand new object has a valid value in the transient selectedRange attribute
        self.primitiveSelectedRange = NSNotFoundRange;
        
        // observe changes in the Note object core data stored styled text, will come in handy when we must keep our display in sync with data that may be changed by the undo/redo system
//        [self addObserver:self
//               forKeyPath:@"noteStyles"
//                  options:NSKeyValueObservingOptionNew
//                  context:KVO_CONTEXT_NOTE_STYLES_CHANGED];
        
    }
    
    return self;
    
}

// OVERRIDDING SETTERS

- (void)setNoteTitle:(NSString *)noteTitle
{
    
    // make sure the title has no blanks or carriage returns at ends
    noteTitle = [noteTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (noteTitle.length == 0) {
        // nil the note name attribute if value is empty
        self.noteName = nil;
        // compute the title to show based on the note contents
        noteTitle = [self titleForEmptyName];
    } else {
        // set the name for the note
        self.noteName = noteTitle;
    }
        
    // assign a proper undo action name
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Note Title", @"Undo Change Note Title")];
    
    [self willChangeValueForKey:@"noteTitle"];
    [self setPrimitiveValue:noteTitle forKey:@"noteTitle"];
    [self didChangeValueForKey:@"noteTitle"];
    
}

// handle the scalar range attribute
- (NSRange)primitiveSelectedRange
{
    
    return _selectedRange;
    
}

- (void)setPrimitiveSelectedRange:(NSRange)primitiveSelectedRange
{
    
    _selectedRange = primitiveSelectedRange;
    
}

- (NSRange)selectedRange
{
    
    [self willAccessValueForKey:@"selectedRange"];
    NSRange range = self.primitiveSelectedRange;
    [self didAccessValueForKey:@"selectedRange"];
    
    if (NSEqualRanges(range, NSNotFoundRange)) {
        // if our transient attribute holds a not found range, try to get the value stored in the backing core data store
        NSString *selectedRangeString = self.selectedRangeString;
        if (selectedRangeString) {
            // got some valid string form the store
            range = NSRangeFromString(selectedRangeString);
        } else {
            // nothing useful from the store, position range at the beginning of text
            range = NSMakeRange(0, 0);
        }
        // make sure our new range is stored in the transient attribute
        self.primitiveSelectedRange = range;
    }
    
    return range;
    
}

- (void)setSelectedRange:(NSRange)selectedRange
{
    
    if (NSEqualRanges(selectedRange, self.selectedRange)) {
        // no op
        return;
    }
    
    [self willChangeValueForKey:@"selectedRange"];
    self.primitiveSelectedRange = selectedRange;
    [self didChangeValueForKey:@"selectedRange"];
    
    // make sure our core data holds the correct string representation
    self.selectedRangeString = NSStringFromRange(selectedRange);
    
}

// handle the scalar frame attribute
- (NSRect)primitiveWindowFrame
{
    
    return _windowFrame;
    
}

- (void)setPrimitiveWindowFrame:(NSRect)primitiveWindowFrame
{
    
    _windowFrame = primitiveWindowFrame;
    
}

- (NSRect)windowFrame
{
    
    [self willAccessValueForKey:@"windowFrame"];
    NSRect frame = self.primitiveWindowFrame;
    [self didAccessValueForKey:@"windowFrame"];
    
    if (NSEqualRects(frame, NSZeroRect)) {
        // if our transient attribute holds a not valid frame, try to get the value stored in the backing core data store
        NSString *windowFrameString = self.windowFrameString;
        if (windowFrameString) {
            // got some valid string form the store
            frame = NSRectFromString(windowFrameString);
        } else {
            // nothing useful from the store, return an invalid rect
            frame = NSZeroRect;
        }
        // make sure our new range is stored in the transient attribute
        self.primitiveWindowFrame = frame;
    }
    
    return frame;
    
}

- (void)setWindowFrame:(NSRect)windowFrame
{
    
    if (NSEqualRects(windowFrame, self.windowFrame)) {
        // no op
        return;
    }
    
    [self willChangeValueForKey:@"windowFrame"];
    self.primitiveWindowFrame = windowFrame;
    [self didChangeValueForKey:@"windowFrame"];
    
    // make sure our core data holds the correct string representation
    self.windowFrameString = NSStringFromRect(windowFrame);
    
}

- (BOOL)objectAvailable
{
    
    if ([self.trashFlag boolValue]) {
        // we're flagged as trash, so we're not available
        return NO;
    }
    
    return [super objectAvailable];
    
}

- (NSTextStorage *)textStorage
{
    
    if (!_textStorage) {
        _textStorage = [[NSTextStorage alloc] initWithAttributedString:self.attributedString];
    }
    
    return _textStorage;
    
}

- (NSUndoManager *)undoManager
{
    
    if (!_undoManager) {
        _undoManager = [[NSUndoManager alloc] init];
    }
    
    return _undoManager;
    
}

@end
