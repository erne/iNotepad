//
//  Note+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Note.h"

@interface Note (Additions)

// returns a full formed note object already inserted in context
+ (Note *)newNoteInManagedObjectContext:(NSManagedObjectContext *)context
                  withName:(NSString *)name
             forCategories:(NSSet *)categories;

+ (Note *)emptyNewNote;

// preferred utility method to set the name of a note
- (void)updateNoteName:(NSString *)name;
// preferred utility method to set the text of a note
- (void)updateNoteText:(NSString *)text;
// preferred utility method to set the style of a note
- (void)updateNoteTextStyle:(NSAttributedString *)textStyle;
// preferred utility method to get the style of a note
- (NSAttributedString *)textStyle;
// public utility method to get the title derived from text
- (NSString *)titleForEmptyName;

@end
