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

/*!
 @class NPCategory
 
 NPCategory is a subclass of the managed object class that mantains a relationship toward notes
 */
@interface NPCategory : NSManagedObject
{
    
    // flag to signal we're being refreshed
    BOOL _refreshing;
    
}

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


- (void)refresh;
- (BOOL)isRefreshing;

@end
