//
//  Note+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Note+Additions.h"

@interface Note (Private)

- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax;

@end

const NSString *kEMPTY_NOTE_NAME = @"…";

@implementation Note (Additions)

// returns a full formed note object already inserted in context
+ (Note *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                               withName:(NSString *)name
                          forCategories:(NSSet *)categories
{
    
    if (!context) {
        return nil;
    }
    
    NSString *kEmptyNoteName = NSLocalizedString(@"New note", @"New note");
    
    Note *newNote = [NSEntityDescription insertNewObjectForEntityForName:@"Note" inManagedObjectContext:context];
    
    // If appropriate, configure the new managed object.
    newNote.noteName = name;
    newNote.noteTitle = (name ? name : kEmptyNoteName);
    if (categories) {
        [newNote addCategories:categories];
    }
    
    return newNote;
    
}

+ (Note *)emptyNewNote
{
    
    static Note *emptyNewNote = nil;
    
    if (!emptyNewNote) {
        NSManagedObjectModel *model = [NSManagedObjectModel mergedModelFromBundles:nil];
        NSEntityDescription *entity = [[model entitiesByName] objectForKey:@"Note"];
        emptyNewNote = [[Note alloc] initWithEntity:entity insertIntoManagedObjectContext:nil];
        emptyNewNote.noteTitle = NSLocalizedString(@"New note", @"New note");
    }
    
    return emptyNewNote;
    
}

//// OVERRIDDING ACCESSOR METHOD IN CATEGORY, DISCOURAGED BUT PLENTY USEFUL
- (void)setNoteStyles:(NSData *)noteStyles
{
    
    [self willChangeValueForKey:@"noteStyles"];
    [self setPrimitiveNoteStyles:noteStyles];
    [self updateNoteText:[self textStyle].string];
    [self didChangeValueForKey:@"noteStyles"];
    
}

// private method to derive a title from the text
- (NSString *)noteName:(NSString *)inTitle maxLength:(NSInteger)inMax
{
	
    NSString *kEmptyNoteName = NSLocalizedString(@"New note", @"New note");
    
    if (inTitle.length == 0) {
        return kEmptyNoteName;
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
	
	// get only alphanumeric chars
	NSMutableCharacterSet *validCharacters = [NSMutableCharacterSet alphanumericCharacterSet];
	[validCharacters formUnionWithCharacterSet:[NSCharacterSet whitespaceCharacterSet]];
	[validCharacters formUnionWithCharacterSet:[NSCharacterSet punctuationCharacterSet]];
	
    
	NSString *tempTitle; 
	if ([scanner scanCharactersFromSet:validCharacters
							intoString:&tempTitle]) {
		// trim the string
		noteTitle = [tempTitle stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
	}
    
	if ([noteTitle isEqualToString:@""]) {
		// use "..." ellipsis for empty notes
		noteTitle = kEmptyNoteName;
	} else {
		if ((inMax > 0) && ([noteTitle length] > inMax)) {
			// we truncate the string with an ellipsis if it's too long 
			noteTitle = [[noteTitle substringToIndex:inMax] stringByAppendingString:[NSString stringWithUTF8String:"…"]];
		}
	}
	
	return noteTitle;
	
}

// preferred utility method to set the name of a note, it updates the noteTitle property used to deal with empty names
- (void)updateNoteName:(NSString *)name
{
    
    self.noteName = name;
    
    [self setPrimitiveValue:(name ? name : [self titleForEmptyName]) forKey:@"noteTitle"];
//    self.noteTitle = (name ? name : [self titleForEmptyName]);
    
}

// preferred utility method to set the text of a note, it updates the noteTitle property used to deal with empty names
- (void)updateNoteText:(NSString *)text
{
    
    self.noteText = text;
    
    if (!self.noteName) {
        self.noteTitle = [self titleForEmptyName];
    }
    
    self.noteModified = [NSDate date];
    
}

// preferred utility method to set the style of a note, it takes a dictionary and archives it into the blob field textStyle
- (void)updateNoteTextStyle:(NSAttributedString *)textStyle
{
    
	// get the styled RTF data
	NSData *rtfData;
	if ([textStyle containsAttachments]) {
		// get the styled RTFD data with image
		rtfData = [textStyle RTFDFromRange:NSMakeRange(0, [textStyle length]) documentAttributes:NULL];
	} else {
		// get the styled RTF data
		rtfData = [textStyle RTFFromRange:NSMakeRange(0, [textStyle length]) documentAttributes:NULL];
	}
    
    self.noteStyles = rtfData;
    
    [self updateNoteText:textStyle.string];
    
}

// preferred utility method to get the stle of a note, it retrieves the data from the blob field textStyle and returns an attributed string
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
		
	} else {
		
		// just an empty string
		attributedString = [[NSAttributedString alloc]
							 initWithString:@""]; 
        
	}

    return attributedString;
    
}

// public utility method to get the title derived from text
- (NSString *)titleForEmptyName
{
    
    return [self noteName:self.noteText maxLength:150];
    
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

// add KVO info for the noteTitle prop
+ (NSSet *)keyPathsForValuesAffectingNoteTitle
{
    
    return [NSSet setWithObjects:@"name", @"noteText", nil];
    
}

@end
