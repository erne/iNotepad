//
//  NPCategory.h
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class NPNote;

//@protocol CategoryProxy <NSObject>
//
//@property (nonatomic, retain) NSString * categoryName;
//@property (nonatomic, retain) NSNumber * position;
//@property (nonatomic, retain) NSSet *notes;
//
//- (id)initWithCategory:(id)category;
//
//- (void)addNotesObject:(Note *)value;
//- (void)removeNotesObject:(Note *)value;
//- (void)addNotes:(NSSet *)values;
//- (void)removeNotes:(NSSet *)values;
//
//- (NSImage *)categoryIcon;
//- (BOOL)editable;
//
//- (id)identifier;
//
//@end

@interface NPCategory : NSManagedObject

@property (nonatomic, retain) NSString * categoryID;
@property (nonatomic, retain) NSString * categoryName;
@property (nonatomic, retain) NSNumber * position;
@property (nonatomic, retain) NSSet *notes;
@end

@interface NPCategory (CoreDataGeneratedAccessors)

- (void)addNotesObject:(NPNote *)value;
- (void)removeNotesObject:(NPNote *)value;
- (void)addNotes:(NSSet *)values;
- (void)removeNotes:(NSSet *)values;

@end
