//
//  NPNote+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPNote.h"

/*!
 @category NPNote (Additions)
 
 Useful additions to the NPNote managed object subclass.
 */
@interface NPNote (Additions)

// class methods

/*!
 Returns the name of the entity represented by this managed object.
 */
+ (NSString *)entityName;

/*!
 Returns an attributed string formatted with the default settings.
 */
+ (NSAttributedString *)emptyStyle;

/*!
 Returns a full formed note object already inserted in context.
 */
+ (NPNote *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                  withName:(NSString *)name
             forCategories:(NSSet *)categories;

/*!
 Returns a full formed note object already inserted in context marked as trashable.
 */
+ (NPNote *)newEmptyNoteInManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Copies data from the passed note and returns a full formed note object already inserted in context.
 */
+ (NPNote *)noteWithNote:(NPNote *)note
  inManagedObjectContext:(NSManagedObjectContext *)context
           forCategories:(NSSet *)categories;

/*!
 Resets the passed note object and assigns to it the new passed name and categories.
 */
+ (void)blankNote:(NPNote *)note
         withName:(NSString *)name
    forCategories:(NSSet *)categories;

/*!
 Resets last import flags.
 */
+ (void)resetLastImportFlagsInManagedObjectContext:(NSManagedObjectContext *)context;

// instance methods

// preferred utility method to set the name of a note
//- (void)updateNoteName:(NSString *)name;

/*!
 Preferred utility method to set the text of a note.
 */
- (void)updateNoteText:(NSString *)text;

/*!
 Preferred utility method to set the style of a note, it takes an attributed string and archives it into the core data attribute noteStyles.
 */
- (void)setAttributedString:(NSAttributedString *)attributedString;

/*!
 Preferred utility method to get the style of a note, it retrieves the data from the core data attribute noteStyles and returns an attributed string.
 */
- (NSAttributedString *)attributedString;

/*!
 Utility method to get raw attributed string.
 */
- (NSAttributedString *)textStyle;

/*!
 Utility method to get the note text data either as an attributed string or a plain text string.
 */
- (id)noteTextData;

/*!
 Utility method to set default note style.
 */
- (void)setDefaultStyle;

/*!
Utility method to refresh the text storage
 */
- (void)refreshTextStorage;

/*!
 Utility method to get the title derived from text.
 */
- (NSString *)titleForEmptyName;

/*!
 Utility method to get the names of linked categories separated by the passed separator string. Returns nil if no valid category is inked.
 */
- (NSString *)categoryNamesSeparatedBy:(NSString *)separator;

/*!
 Utility method to check for emptiness, will return YES if the note has no name and no text.
 */
- (BOOL)noteEmpty;

/*!
 Utility method to get the URI representation of the note.
 */
- (id)identifier;

@end
