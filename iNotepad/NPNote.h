//
//  NPNote.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 02-02-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "NPCategory.h"

//@class NPCategory;

/*!
 @class NPNote
 
 NPNote is a subclass of the managed object class that holds all data needed to represent a note and mantains a relationship toward categories
 */
@interface NPNote : NSManagedObject

@property (nonatomic, retain) NSNumber * label;
@property (nonatomic, retain) NSNumber * lastImportFlag;
@property (nonatomic, retain) NSDate * noteCreated;
@property (nonatomic, retain) NSDate * noteModified;
@property (nonatomic, retain) NSString * noteName;
@property (nonatomic, retain) NSData * noteStyles;
@property (nonatomic, retain) NSString * noteText;
@property (nonatomic, retain) NSString * noteTitle;
@property (nonatomic, retain) NSNumber * omitFlag;
@property (nonatomic, retain) NSString * selectedRangeString;
@property (nonatomic, retain) NSNumber * selFlag;
@property (nonatomic, retain) NSNumber * trashFlag;
@property (nonatomic, retain) NSString * windowFrameString;
@property (nonatomic, retain) NSNumber * windowRulerVisible;
@property (nonatomic, retain) NSNumber * windowTagsVisible;
@property (nonatomic, retain) NSSet *categories;

// erne additions - transient properties
/*!
 @var selectedRange
 
 The selectedRange property is used to remember the user selection when the note was last edited.
 It is a transient attribute backed by the string attribute selectedRangeString in the core data model.
 */
@property (nonatomic, assign) NSRange selectedRange;
@property (nonatomic, assign) NSRange primitiveSelectedRange;

/*!
 @var windowFrame
 
 The windowFrame property is used to remember the frame of the separate window for the note.
 It is a transient attribute backed by the string attribute windowFrameString in the core data model.
 */
@property (nonatomic, assign) NSRect windowFrame;
@property (nonatomic, assign) NSRect primitiveWindowFrame;

/*!
 @var textStorage
 
 The text storage is unique to the note and allows simultaneous editing in different windows as well unlimited undos.
 */
@property (strong, nonatomic) NSTextStorage *textStorage;

/*!
 @var undoManager
 
 The undo manager is unique to the note and allows for unlimited undos on its text storage.
 */
@property (readonly, strong, nonatomic) NSUndoManager *undoManager;

@end

@interface NPNote (CoreDataGeneratedAccessors)

- (void)addCategoriesObject:(NPCategory *)value;
- (void)removeCategoriesObject:(NPCategory *)value;
- (void)addCategories:(NSSet *)values;
- (void)removeCategories:(NSSet *)values;

@end
