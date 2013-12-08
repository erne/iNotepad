//
//  NPNote+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPNote+Additions.h"

@interface NPNote (Private)

- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax;
- (NSAttributedString *)textStyle;

@end

//const NSString *kEMPTY_NOTE_NAME = @"";
NSString *emptyNoteName = nil; //NSLocalizedString(@"New note", @"New note");

@implementation NPNote (Additions)

+ (NSString *)entityName
{
    
    return @"Note";
    
}

// returns a full formed note object already inserted in context
+ (NPNote *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                               withName:(NSString *)name
                          forCategories:(NSSet *)categories
{
    
    if (!context) {
        return nil;
    }
    
//    NSString *kEmptyNoteName = NSLocalizedString(@"New note", @"New note");
    
    NPNote *newNote = [NSEntityDescription insertNewObjectForEntityForName:[self entityName]
                                                    inManagedObjectContext:context];
    
    // configure the new managed object.
    newNote.noteName = name;
    newNote.noteTitle = (name ? name : emptyNoteName);
//    newNote.noteCreated = [NSDate date];
    newNote.noteModified = newNote.noteCreated = [NSDate date];
    newNote.categories = categories;
    
    [newNote setDefaultStyle];
    
//    if (categories) {
//        [newNote addCategories:categories];
//    }
    
//    [newNote updateAttributedString:[self emptyStyle]];
    
    return newNote;
    
}

// returns a full formed note object already inserted in context and marked as trashable
+ (NPNote *)newEmptyNoteInManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NPNote *emptyNote;
        
    @synchronized(self)
    {
        
        // make this action transparent to undo
        [context processPendingChanges];
        [context.undoManager disableUndoRegistration];
        
        // fetch all notes marked as trashable
        NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] initWithEntityName:[self entityName]];
        [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"trashFlag = YES"]];
        NSError * __autoreleasing error;
        NSArray *result = [context executeFetchRequest:fetchRequest
                                                 error:&error];
        if (!result) {
            NSLog(@"Error fetching newFlag note: %@", error.localizedDescription);
        } else {
            if (result.count > 0) {
                // some found, keep first and delete the rest (if any)
                emptyNote = result[0];
                for (NSInteger i = 1; i < result.count; i++) {
                    [context deleteObject:result[i]];
                }
                // fill it with blank info
                emptyNote.noteName = nil;
                emptyNote.noteTitle = emptyNoteName;
//                emptyNote.noteCreated = [NSDate date];
                emptyNote.noteModified = emptyNote.noteCreated = [NSDate date];
                emptyNote.categories = nil;

                [emptyNote setDefaultStyle];
//                [emptyNote updateAttributedString:[self emptyStyle]];

            } else {
                // nothing found, build a new one
                emptyNote = [[self class] newNoteInManagedObjectContext:context
                                                               withName:nil
                                                          forCategories:nil];
                emptyNote.trashFlag = @(YES);
            }
        }
        
        [context processPendingChanges];
        [context.undoManager enableUndoRegistration];
        
    }
    
    return  emptyNote;
    
}

// reset last import flags
+ (void)resetLastImportFlagsInManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:[NPNote entityName]];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"lastImportFlag = YES"];
    [fetchRequest setPredicate:predicate];
    
    NSError * __autoreleasing error;
    NSArray *lastImportedNotes = [context executeFetchRequest:fetchRequest
                                                              error:&error];
    
    
    if (lastImportedNotes) {

        [lastImportedNotes setValue:@(NO) forKey:@"lastImportFlag"];

    } else {
        
        NSLog(@"Error fetching last imported notes: %@", error.localizedDescription);
        
    }
    
}

//// OVERRIDDING ACCESSOR METHOD IN NOTE, DISCOURAGED BUT PLENTY USEFUL
//- (void)setNoteStyles:(NSData *)noteStyles
//{
//    
//    // disable undo registration for text changes, leaving undo capabilities only while inside the note
////    [self.managedObjectContext processPendingChanges];
////    [self.managedObjectContext.undoManager disableUndoRegistration];
//    [self.managedObjectContext.undoManager beginUndoGrouping];
//    [self.managedObjectContext.undoManager setActionName:[NSString stringWithFormat:NSLocalizedString(@"Changes in Note “%@”", @"Undo Changes in Note"), self.noteTitle]];
//    [self willChangeValueForKey:@"noteStyles"];
//    [self setPrimitiveNoteStyles:noteStyles];
//    
//    [self updateNoteText:[self textStyle].string];
//    
//    [self didChangeValueForKey:@"noteStyles"];
//    [self.managedObjectContext.undoManager endUndoGrouping];
////    [self.managedObjectContext processPendingChanges];
////    [self.managedObjectContext.undoManager enableUndoRegistration];
//
//
//}

//- (void)setNoteTitle:(NSString *)noteTitle
//{
//
//    noteTitle = [noteTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
//    if (noteTitle.length == 0) {
//        // nil the note name if value is empty
//        self.noteName = nil;
//        // compute the title to show based on the note contents
//        noteTitle = [self titleForEmptyName];
//    } else {
//        // set the name for the note
//        self.noteName = noteTitle;
//    }
//
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Note Title", @"Undo Change Note Title")];
//
//    [self willChangeValueForKey:@"noteTitle"];
//    [self setPrimitiveNoteTitle:noteTitle];
//    [self didChangeValueForKey:@"noteTitle"];
//
//}

// private methods to derive a title from the text

- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax
{
	
//    NSString *kEmptyNoteName = NSLocalizedString(@"New note", @"New note");
    
    if (inTitle.length == 0) {
        return emptyNoteName;
    }
    
	// the result var
	NSString *noteTitle;
	
	// remove the eventual token objects in title (strange that the scanner can't handle these)
	noteTitle = [inTitle stringByReplacingOccurrencesOfString:@"\ufffc" withString:@""];
    
	// the scanner
	NSScanner *scanner = [NSScanner scannerWithString:noteTitle];
	
	// reach first end of line
	[scanner scanUpToCharactersFromSet:[NSCharacterSet newlineCharacterSet] intoString:&noteTitle];
	
	// a new scanner object
	scanner = [NSScanner scannerWithString:noteTitle];
    // scanners ignore spaces by default, how bizarre! Tell it to ignore nothing
    scanner.charactersToBeSkipped = nil;
	
	// get only alphanumeric chars
	NSMutableCharacterSet *invalidCharacters = [NSMutableCharacterSet illegalCharacterSet];
	[invalidCharacters formUnionWithCharacterSet:[NSCharacterSet controlCharacterSet]];
    NSCharacterSet *validCharacters = [invalidCharacters invertedSet];
	
    
	NSString *tempTitle; 
	if ([scanner scanCharactersFromSet:validCharacters
							intoString:&tempTitle]) {
		// trim the string
		noteTitle = [tempTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
	}
    
	if ([noteTitle isEqualToString:@""]) {
		// use "..." ellipsis for empty notes
		noteTitle = emptyNoteName;
	} else {
		if ((inMax > 0) && ([noteTitle length] > inMax)) {
			// we truncate the string with an ellipsis if it's too long 
			noteTitle = [[noteTitle substringToIndex:inMax] stringByAppendingString:[NSString stringWithUTF8String:"…"]];
		}
	}
	
	return noteTitle;
	
}

// preferred utility method to set the name of a note, it updates the noteTitle property used to deal with empty names
//- (void)updateNoteName:(NSString *)name
//{
//    
//    self.noteName = name;
//
//    NSString *noteTitle = name;
//    if (!noteTitle) {
//        
//        noteTitle = [self titleForEmptyName];
//        
//    }
//    
//    if (![self.noteTitle isEqualToString:noteTitle]) {
//        
//        self.noteTitle = noteTitle;
//        
//    }
//
//
////    [self setPrimitiveNoteTitle:(name ? name : [self titleForEmptyName])];
////    [self setPrimitiveValue:(name ? name : [self titleForEmptyName]) forKey:@"noteTitle"];
////    self.noteTitle = (name ? name : [self titleForEmptyName]);
//    
//}

// preferred utility method to set the text of a note, it updates the noteTitle property used to deal with empty names
- (void)updateNoteText:(NSString *)text
{
    
    self.noteText = text;
    
    if (!self.noteName) {
        NSString *noteTitle = [self titleForEmptyName];
        if (!(self.noteTitle == noteTitle)) {
 
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager disableUndoRegistration];
            
            [self willChangeValueForKey:@"noteTitle"];
            [self setPrimitiveValue:noteTitle forKey:@"noteTitle"];
            [self didChangeValueForKey:@"noteTitle"];
            
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager enableUndoRegistration];

//            // we're calling this function from Note text setter, delay this operation to make it noticed by the controllers
//            double delayInSeconds = .1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                
//                [self.managedObjectContext processPendingChanges];
//                [self.managedObjectContext.undoManager disableUndoRegistration];
//                
//                [self willChangeValueForKey:@"noteTitle"];
//                [self setPrimitiveValue:noteTitle forKey:@"noteTitle"];
//                [self didChangeValueForKey:@"noteTitle"];
//                
//                [self.managedObjectContext processPendingChanges];
//                [self.managedObjectContext.undoManager enableUndoRegistration];
//                
//            });

        }
    }
    
    self.noteModified = [NSDate date];
    
}

// preferred utility method to set the style of a note, it takes an attributed string and archives it into the blob field textStyle
- (void)updateAttributedString:(NSAttributedString *)attributedString
{
    
	// get the styled RTF data
	NSData *rtfData;
	if ([attributedString containsAttachments]) {
		// get the styled RTFD data with image
		rtfData = [attributedString RTFDFromRange:NSMakeRange(0, [attributedString length]) documentAttributes:NULL];
	} else {
		// get the styled RTF data
		rtfData = [attributedString RTFFromRange:NSMakeRange(0, [attributedString length]) documentAttributes:NULL];
	}
    
    self.noteStyles = rtfData;
    
    [self updateNoteText:attributedString.string];
    
}

- (NSAttributedString *)textStyle
{
    
	// init var
	NSAttributedString *attributedString = nil;
    
    // get the styled data
	NSData *rtfData = self.noteStyles;
    
	if (rtfData) {
		
		// try to get the RTFD data
		attributedString = [[NSAttributedString alloc]
                            initWithRTFD:rtfData
                            documentAttributes:NULL];
		
		if (!attributedString) {
			// try to get the plain RTF data
			attributedString = [[NSAttributedString alloc]
                                initWithRTF:rtfData
                                documentAttributes:NULL];
		}
        
    }
    
    return attributedString;
    
}

+ (NSAttributedString *)emptyStyle
{
    
    // default font
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSData *data = [userDefaults objectForKey:kDefaultFontKey];
	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:data];
    data = [userDefaults objectForKey:kDefaultFontColorKey];
    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchiveObjectWithData:data];

    return [[NSAttributedString alloc] initWithString:@" " attributes:@{NSFontAttributeName : defaultFont,
                                                                        NSForegroundColorAttributeName : defaultFontColor}];

}

// preferred utility method to get the style of a note, it retrieves the data from the blob field textStyle and returns an attributed string
- (NSAttributedString *)attributedString
{

	// get the styled data
	NSAttributedString *attributedString = [self textStyle];
    
	if (!attributedString) {
		
        // give the plain text a try
        NSString *noteString = self.noteText;

        if (!noteString) {
            // avoid returning a nil object
            noteString = @"";
        }

		// just plain string
		attributedString = [[NSAttributedString alloc] initWithString:noteString]; 
        
	}

    return attributedString;
    
}

// utility method to get the note data
- (id)noteTextData
{
	
	// init var
	NSString *noteString = nil;
	
    // init var
    NSAttributedString *attributedString = [self textStyle];
    
    if (attributedString) {
        // we got a styled text, return it
        return attributedString;
    } else {
        // give the plain text a try
        noteString = self.noteText;
    }
	
	if (!noteString) {
		// avoid returning a nil object
		noteString = @"";
	}
	
	// return a plain string as last resort
	return noteString;
	
}

// public utility method to set default note's style
- (void)setDefaultStyle
{
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    [self updateAttributedString:[[self class] emptyStyle]];
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
}

// public utility method to get the title derived from text
- (NSString *)titleForEmptyName
{
    
    return [self noteName:self.noteText maxLength:150];
    
}

- (BOOL)noteEmpty
{

    BOOL noteEmpty = ((!self.noteName ||
                       [self.noteName isEqualToString:@""] ||
                       NSEqualRanges(NSNotFoundRange, [self.noteName rangeOfCharacterFromSet:[[NSCharacterSet whitespaceAndNewlineCharacterSet] invertedSet]])) &&
                      (!self.noteText ||
                       [self.noteText isEqualToString:@""] ||
                       NSEqualRanges(NSNotFoundRange, [self.noteText rangeOfCharacterFromSet:[[NSCharacterSet whitespaceAndNewlineCharacterSet] invertedSet]])));
    
    return noteEmpty;
    
}

//- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
//{
//    
//    if ([keyPath isEqualToString:@"noteStyles"]) {
//        
//        [self updateNoteText:[self textStyle].string];
//        
//    }
//    
//}

- (id)identifier
{
    
    return self.objectID.URIRepresentation;
    
}

// add KVO info for the noteTitle prop
//+ (NSSet *)keyPathsForValuesAffectingNoteTitle
//{
//    
//    return [NSSet setWithObjects:@"noteName", @"noteText", nil];
//    
//}

@end
