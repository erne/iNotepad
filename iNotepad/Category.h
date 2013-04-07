//
//  Category.h
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class Note;

@interface Category : NSManagedObject

@property (nonatomic, retain) NSString * categoryName;
@property (nonatomic, retain) NSNumber * position;
@property (nonatomic, retain) NSSet *notes;
@end

@interface Category (CoreDataGeneratedAccessors)

- (void)addNotesObject:(Note *)value;
- (void)removeNotesObject:(Note *)value;
- (void)addNotes:(NSSet *)values;
- (void)removeNotes:(NSSet *)values;

@end
