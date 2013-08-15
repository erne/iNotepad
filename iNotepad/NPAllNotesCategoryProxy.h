//
//  NPAllNotesCategoryProxy.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

//@class Category;
//@class Note;

@interface NPAllNotesCategoryProxy : NSObject

@property (nonatomic, retain) NSString * categoryName;
@property (nonatomic, retain) NSNumber * position;
@property (nonatomic, retain) NSSet *notes;

- (id)initWithDictionary:(NSDictionary *)categoryDictionary
  inManagedObjectContext:(NSManagedObjectContext *)context;

- (void)addNotesObject:(NSManagedObject *)value;
- (void)removeNotesObject:(NSManagedObject *)value;
- (void)addNotes:(NSSet *)values;
- (void)removeNotes:(NSSet *)values;

- (NSImage *)categoryIcon;
- (BOOL)editable;

- (id)identifier;

@end
