//
//  NPNote.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 21-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNote.h"
#import "NPCategory.h"
#import "NPNote+Additions.h"

//#import "NPNoteUndo.h"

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
@dynamic selFlag;
@dynamic trashFlag;
@dynamic selectedRangeString;
@dynamic categories;

// erne additions - transient properties
@synthesize selectedRange = _selectedRange;
//@synthesize undoManager = _undoManager;

// OVERRIDDING SETTERS
- (void)setNoteStyles:(NSData *)noteStyles
{
    
    [self.managedObjectContext.undoManager beginUndoGrouping];
    [self.managedObjectContext.undoManager setActionName:[NSString stringWithFormat:NSLocalizedString(@"Changes in Note “%@”", @"Undo Changes in Note"), self.noteTitle]];
    [self willChangeValueForKey:@"noteStyles"];
    [self setPrimitiveValue:noteStyles forKey:@"noteStyles"];
    
    [self updateNoteText:[self textStyle].string];
    
    [self didChangeValueForKey:@"noteStyles"];
    [self.managedObjectContext.undoManager endUndoGrouping];

}

- (void)setNoteTitle:(NSString *)noteTitle
{
    
    noteTitle = [noteTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (noteTitle.length == 0) {
        // nil the note name if value is empty
        self.noteName = nil;
        // compute the title to show based on the note contents
        noteTitle = [self titleForEmptyName];
    } else {
        // set the name for the note
        self.noteName = noteTitle;
    }
    
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Note Title", @"Undo Change Note Title")];
    
    [self willChangeValueForKey:@"noteTitle"];
    [self setPrimitiveValue:noteTitle forKey:@"noteTitle"];
    [self didChangeValueForKey:@"noteTitle"];
    
}

- (id)initWithEntity:(NSEntityDescription *)entity insertIntoManagedObjectContext:(NSManagedObjectContext *)context
{
    
    self = [super initWithEntity:entity insertIntoManagedObjectContext:context];
    if (self) {
        self.primitiveSelectedRange = NSNotFoundRange;
    }
    
    return self;
    
}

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
        NSString *selectedRangeString = self.selectedRangeString;
        if (selectedRangeString) {
            range = NSRangeFromString(selectedRangeString);
        } else {
            range = NSMakeRange(0, 0);
        }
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
    
    self.selectedRangeString = NSStringFromRange(selectedRange);
    
}

//- (NSUndoManager*)undoManager
//{
//    
//    // lazy creation on demand
//    if (!_undoManager) {
//        _undoManager = [[NPNoteUndo alloc] init];
//    }
//    
//    return _undoManager;
//    
//}

@end
