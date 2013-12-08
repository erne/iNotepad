//
//  NPNote+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPNote.h"

@interface NPNote (Additions)

// class methods

// returns the entity name
+ (NSString *)entityName;

// returns an attributed string formatted with the default settings
+ (NSAttributedString *)emptyStyle;

// returns a full formed note object already inserted in context
+ (NPNote *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                  withName:(NSString *)name
             forCategories:(NSSet *)categories;

// returns a full formed note object already inserted in context marked as trashable
+ (NPNote *)newEmptyNoteInManagedObjectContext:(NSManagedObjectContext *)context;

// reset last import flags
+ (void)resetLastImportFlagsInManagedObjectContext:(NSManagedObjectContext *)context;

// instance methods

// preferred utility method to set the name of a note
//- (void)updateNoteName:(NSString *)name;
// preferred utility method to set the text of a note
- (void)updateNoteText:(NSString *)text;
// preferred utility method to set the style of a note
- (void)updateAttributedString:(NSAttributedString *)attributedString;
// preferred utility method to get the style of a note
- (NSAttributedString *)attributedString;
// utility method to get raw attribured string
- (NSAttributedString *)textStyle;
// utility method to get the raw note data
- (id)noteTextData;
// public utility method to set default note's style
- (void)setDefaultStyle;
// public utility method to get the title derived from text
- (NSString *)titleForEmptyName;
// public utility method to check for emptiness
- (BOOL)noteEmpty;

- (id)identifier;

@end
