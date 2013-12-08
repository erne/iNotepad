//
//  NPNote.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 21-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class NPCategory;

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
@property (nonatomic, retain) NSNumber * selFlag;
@property (nonatomic, retain) NSNumber * trashFlag;
@property (nonatomic, retain) NSString * selectedRangeString;
@property (nonatomic, retain) NSSet *categories;
// erne additions - transient property
@property (nonatomic, assign) NSRange selectedRange;
@property (nonatomic, assign) NSRange primitiveSelectedRange;
//@property (strong, nonatomic) NSUndoManager *undoManager;
@end

@interface NPNote (CoreDataGeneratedAccessors)

- (void)addCategoriesObject:(NPCategory *)value;
- (void)removeCategoriesObject:(NPCategory *)value;
- (void)addCategories:(NSSet *)values;
- (void)removeCategories:(NSSet *)values;

// erne additions
//- (void)setPrimitiveNoteStyles:(NSData *)styleData;
//- (void)setPrimitiveNoteTitle:(NSString *)noteTitle;

@end
