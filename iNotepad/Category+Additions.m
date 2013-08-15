//
//  Category+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Category+Additions.h"
#import "Note+Additions.h"

#define CATEGORY_ICON [NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"categoryAll"]

@implementation Category (Additions)

+ (NSString *)entityName
{
    
    return @"Category";
    
}

+ (NSArray *)categoriesInPositions:(NSArray *)positions
            inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // the object to return
    NSArray *categories = nil;
    
    NSFetchRequest *prefRequest = [NSFetchRequest fetchRequestWithEntityName:@"Category"];
    NSPredicate *prefPredicate = [NSPredicate predicateWithFormat:@"position in %@", positions];
    [prefRequest setPredicate:prefPredicate];
    
    NSError * __autoreleasing error = nil;
    categories = [context executeFetchRequest:prefRequest error:&error];
    if (!categories) {
        NSLog(@"Error on fetching categories in positions %@. Error: %@", positions, error);
    }
    
    return categories;
}

//// OVERRIDDING ACCESSOR METHOD IN CATEGORY, DISCOURAGED BUT PLENTY USEFUL
- (void)setCategoryName:(NSString *)categoryName
{
        
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Category Name", @"Undo Change Category Name")];
    
    [self willChangeValueForKey:@"categoryName"];
    [self setPrimitiveCategoryName:categoryName];
    [self didChangeValueForKey:@"categoryName"];
    
}

//- (NSSet *)notes
//{
//    
//    [self willAccessValueForKey:@"notes"];
//    NSSet *notes = [self primitiveValueForKey:@"notes"];
////    if (notes.count == 0) {
////        notes = [NSSet setWithObject:[Note emptyNewNote]];
////    }    
//    [self didAccessValueForKey:@"notes"];
//    return notes;
//    
//}

- (NSImage *)categoryIcon
{
    
    static NSImage *categoryIcon;
    static NSImage *categoryAllIcon;
    
    if (!categoryIcon) {
        categoryIcon = CATEGORY_ICON;
    }
    if (!categoryAllIcon) {
        categoryAllIcon = CATEGORY_ALL_ICON;
    }
    
    if (self.position.integerValue == -1) {
        return categoryAllIcon;
    }
    
    return categoryIcon;
    
}

- (BOOL)editable
{

    if (self.position.integerValue < 0) {
        return NO;
    }
    
    return YES;
    
}

- (id)identifier
{

    return self.objectID.URIRepresentation;
    
}

@end
