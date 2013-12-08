//
//  NPCategoryProxy.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NPCategory+Additions.h"

@class Note;

@interface NPCategoryProxy : NSObject //<CategoryProxy>

@property (nonatomic, retain) NSString * categoryName;
@property (nonatomic, retain) NSNumber * position;
@property (nonatomic, retain) NSSet *notes;

- (id)initWithCategory:(id)category;

- (void)addNotesObject:(Note *)value;
- (void)removeNotesObject:(Note *)value;
- (void)addNotes:(NSSet *)values;
- (void)removeNotes:(NSSet *)values;

- (NSImage *)categoryIcon;
- (BOOL)editable;

- (id)identifier;

@end
