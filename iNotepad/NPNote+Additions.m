//
//  NPNote+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPNote+Additions.h"
#import "NSAttributedString+Additions.h"

@interface NPNote (Private)
- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax;
- (NSAttributedString *)textStyle;

@end

// empty note name is set to nil, so the interface will use its placeholder
NSString *emptyNoteName = nil;
// other possible options
//const NSString *kEMPTY_NOTE_NAME = @"";
//NSLocalizedString(@"New note", @"New note");


@implementation NPNote (Additions)

+ (NSString *)entityName
{
    
    return @"Note";
    
}

// utility method sets note properties to the default state, assigns it a name and links it to the passed categories
+ (void)blankNote:(NPNote *)note
         withName:(NSString *)name
    forCategories:(NSSet *)categories;
{
    
    // configure the new managed object.
    note.noteName = name;
    note.noteTitle = name; // (name ? name : emptyNoteName); would be nil anyway
    note.noteCreated = [NSDate date];
    note.noteModified = note.noteCreated;
    note.categories = categories;
    
    [note setDefaultStyle];

}

+ (NSAttributedString *)emptyStyle
{
    
    // default font
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSData *data = [userDefaults objectForKey:kDefaultFontKey];
	NSFont *defaultFont = [NSKeyedUnarchiver unarchivedObjectOfClass:NSFont.class
                                                            fromData:data
                                                               error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:data];
    data = [userDefaults objectForKey:kDefaultFontColorKey];
    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchivedObjectOfClass:NSColor.class
                                                                  fromData:data
                                                                     error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:data];
//    data = [userDefaults objectForKey:kDefaultParagraphStyleKey];
//    NSParagraphStyle *defaultParagraphStyle = [NSKeyedUnarchiver unarchiveObjectWithData:data];
    
    return [[NSAttributedString alloc] initWithString:@"" attributes:@{NSFontAttributeName : defaultFont,
                                                                        NSForegroundColorAttributeName : defaultFontColor}];
    
}

// returns a full formed note object already inserted in context
+ (NPNote *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                               withName:(NSString *)name
                          forCategories:(NSSet *)categories
{
    
    if (!context) {
        // context must not be nil
        return nil;
    }
    
    NPNote *newNote = [NSEntityDescription insertNewObjectForEntityForName:[self entityName]
                                                    inManagedObjectContext:context];
    
    // configure the new managed object
    [self blankNote:newNote
           withName:name
      forCategories:categories];
    
    return newNote;
    
}

// returns a full formed note object already inserted in context and marked as trashable
+ (NPNote *)newEmptyNoteInManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NPNote *emptyNote;
        
    @synchronized(context)
    {
        
        // make this action transparent to undo
        [context processPendingChanges];
        [context.undoManager disableUndoRegistration];

        NSError * __autoreleasing error;
        
        if (context.persistentStoreCoordinator.persistentStores.count > 0) {
            // we're going to fetch this one, so make sure we're up to date
            if (![context save:&error]) {
                NSLog(@"save failed in new empty note creation: %@", error.localizedDescription);
            }
        }

        // fetch all notes marked as trashable
        NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] initWithEntityName:[self entityName]];
        [fetchRequest setPredicate:[NSPredicate predicateWithFormat:@"trashFlag = YES"]];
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
                [[self class] blankNote:emptyNote
                               withName:nil
                          forCategories:nil];

            } else {
                // nothing found, build a new one
                emptyNote = [self newNoteInManagedObjectContext:context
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

+ (NPNote *)noteWithNote:(NPNote *)note
  inManagedObjectContext:(NSManagedObjectContext *)context
           forCategories:(NSSet *)categories;
{
    
	if (!note) {
		return nil;
	}
    
    // for KVO sake, wait to configure categories until the note is fully formed
    NPNote *newNote = [self newNoteInManagedObjectContext:context
                                                 withName:note.noteName
                                            forCategories:nil];
    
    newNote.noteTitle = note.noteTitle;
    newNote.noteStyles = note.noteStyles;
    newNote.noteText = note.noteText;
    newNote.categories = categories;
    
	return newNote;
	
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

// private method to derive a title from the text
- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax
{
    
	// the result var
	NSString *noteTitle;
    
	// remove the eventual token objects in title (strange that the scanner can't handle these)
	noteTitle = [inTitle stringByReplacingOccurrencesOfString:@"\ufffc" withString:@""];
    // check how many attachments were removed
    NSInteger attachmentsRemoved = inTitle.length - noteTitle.length;
    
    // trim the string
    noteTitle = [noteTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    if (noteTitle.length == 0) {
        if (attachmentsRemoved > 0) {
            return attachmentsRemoved == 1 ? NSLocalizedString(@"Picture", @"PictureTitle") : NSLocalizedString(@"Pictures", @"PicturesTitle");
        } else {
            return emptyNoteName;
        }
    }
    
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
		// trim the string again
		noteTitle = [tempTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
	}
    
	if ([noteTitle isEqualToString:@""]) {
		// use nil for empty notes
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
        // the note has no name, it is derived from the text
        NSString *noteTitle = [self titleForEmptyName];
        if (!(self.noteTitle == noteTitle)) {
            // the title needs update
            // make it transparent to undo since it is a derived value
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager disableUndoRegistration];
            
            [self willChangeValueForKey:@"noteTitle"];
            [self setPrimitiveValue:noteTitle forKey:@"noteTitle"];
            [self didChangeValueForKey:@"noteTitle"];
            
            [self.managedObjectContext processPendingChanges];
            [self.managedObjectContext.undoManager enableUndoRegistration];

        }
    }
    
    self.noteModified = [NSDate date];
    
}

//  preferred utility method to set the style of a note, it takes an attributed string and archives it into the core data attribute noteStyles
- (void)setAttributedString:(NSAttributedString *)attributedString
{
    
//    // handle the undo
//    NSUndoManager *undoManager = self.managedObjectContext.undoManager;
//
//    [self.managedObjectContext.undoManager beginUndoGrouping];
//    [self.managedObjectContext.undoManager setActionName:[NSString stringWithFormat:@"%@ “%@”",
//                                                          NSLocalizedString(@"Changes in Note", @"Undo Changes in Note"),
//                                                          (self.noteTitle ? self.noteTitle : NSLocalizedString(@"Empty Note Title", @"Empty Note Title"))]];

	// get the styled RTF data
	NSData *rtfData = [attributedString RTFData];
    
    // make it observable
    [self willChangeValueForKey:@"attributedString"];
    
    // set the core data attribute for style data
    self.noteStyles = rtfData;
    
    // we take care here to update the plain text string in our noteText attribute
    // we also check here the proper name for the note, that can depend on the note text if it has no title explicitly assigned
    [self updateNoteText:[NSString stringWithString:attributedString.string]];
    
    // make it observable
    [self didChangeValueForKey:@"attributedString"];
    
//    [self.managedObjectContext.undoManager endUndoGrouping];

//    [self.managedObjectContext processPendingChanges];
//    [undoManager enableUndoRegistration];

}

// utility method to get raw attributed string
- (NSAttributedString *)textStyle
{
    
    // get the styled data
	NSData *RTFData = self.noteStyles;
    
    return [NSAttributedString attributedStringWithRTFData:RTFData];
    
}

// preferred utility method to get the style of a note, it retrieves the data from the core data attribute noteStyles and returns an attributed string
- (NSAttributedString *)attributedString
{
    
    // make it observable
    [self willAccessValueForKey:@"attributedString"];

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
    
    // make it observable
    [self didAccessValueForKey:@"attributedString"];

    return attributedString;
    
}

// Utility method to get the note text data either as an attributed string or a plain text string
- (id)noteTextData
{
	
	// create a string var
	NSString *noteString = nil;
	
    // try to get an attributed string from the store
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

// Utility method to set default note style
- (void)setDefaultStyle
{
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    [self setAttributedString:[[self class] emptyStyle]];
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
}

// Utility method to refresh the text storage
- (void)refreshTextStorage
{
    
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager disableUndoRegistration];
    [self.textStorage setAttributedString:self.attributedString];
    [self.managedObjectContext processPendingChanges];
    [self.managedObjectContext.undoManager enableUndoRegistration];
    
}

// Utility method to get the title derived from text
- (NSString *)titleForEmptyName
{
    
    return [self noteName:self.noteText maxLength:150];
    
}

- (NSString *)categoryNamesSeparatedBy:(NSString *)separator
{
    
    // get the linked Category objects
    NSArray *linkedCategories = self.categories.allObjects;
    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:linkedCategories.count];
    
    for (NPCategory *category in linkedCategories) {
        if ([category isMemberOfClass:[NPCategory class]]) {
            [categoryNames addObject:category.categoryName];
        }
    }
    
    if (categoryNames.count > 0) {
        // got some valid names
        if (!separator) {
            // make sure we got a separator, default to a comma
            separator = @", ";
        }
        
        return [categoryNames componentsJoinedByString:separator];

    }
    
    // no valid names, return nil
    return nil;
    
}

// Utility method to check for emptiness, will return YES if the note has no name and no text
- (BOOL)noteEmpty
{

    BOOL noteEmpty = ((!self.noteName ||
                       [self.noteName isEqualToString:@""]) &&
                      (!self.noteText ||
                       [self.noteText isEqualToString:@""]));

//    BOOL noteEmpty = ((!self.noteName ||
//                       [self.noteName isEqualToString:@""] ||
//                       NSEqualRanges(NSNotFoundRange, [self.noteName rangeOfCharacterFromSet:[[NSCharacterSet whitespaceAndNewlineCharacterSet] invertedSet]])) &&
//                      (!self.noteText ||
//                       [self.noteText isEqualToString:@""] ||
//                       NSEqualRanges(NSNotFoundRange, [self.noteText rangeOfCharacterFromSet:[[NSCharacterSet whitespaceAndNewlineCharacterSet] invertedSet]])));
    
    return noteEmpty;
    
}

// Utility method to get the URI representation of the note
- (id)identifier
{
    
    return self.objectID.URIRepresentation;
    
}

@end
