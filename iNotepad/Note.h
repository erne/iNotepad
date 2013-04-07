//
//  Note.h
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class Category;

@interface Note : NSManagedObject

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
@property (nonatomic, retain) NSSet *categories;
@end

@interface Note (CoreDataGeneratedAccessors)

- (void)addCategoriesObject:(Category *)value;
- (void)removeCategoriesObject:(Category *)value;
- (void)addCategories:(NSSet *)values;
- (void)removeCategories:(NSSet *)values;

// erne additions
- (void)setPrimitiveNoteStyles:(NSData *)styleData;

@end
