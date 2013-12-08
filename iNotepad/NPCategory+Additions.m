//
//  NPCategory+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPCategory+Additions.h"
#import "NPNote+Additions.h"
#import "NPCalculatedCategory.h"
#import "NPDocumentPreference.h"

#define CATEGORY_ICON [NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"categoryAll"]
#define CATEGORY_SMART_ICON [NSImage imageNamed:@"categorySmart"]

@implementation NPCategory (Additions)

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
//- (void)setCategoryName:(NSString *)categoryName
//{
//        
//    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Category Name", @"Undo Change Category Name")];
//    
//    [self willChangeValueForKey:@"categoryName"];
//    [self setPrimitiveCategoryName:categoryName];
//    [self didChangeValueForKey:@"categoryName"];
//    
//}

- (BOOL)isAffectedByContextChange:(NSNotification *)notification
{
    
    NSSet *changedObjects = notification.userInfo[NSRefreshedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                if ([self.notes containsObject:changedObject]) {
                    return YES;
                }
            }
        }
    }
    
    changedObjects = notification.userInfo[NSUpdatedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if (changedObject == self) {
                return YES;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                if ([self.notes containsObject:changedObject]) {
                    return YES;
                }
            }
        }
    }
    
    changedObjects = notification.userInfo[NSInsertedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                if ([self.notes containsObject:changedObject]) {
                    return YES;
                }
            }
        }
    }
    
    changedObjects = notification.userInfo[NSDeletedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                return YES;
            }
        }
    }
    
    return NO;
    
}

- (void)contextChanged:(NSNotification *)notification
{
    
    NSSet *changedObjects = notification.userInfo[NSRefreshedObjectsKey];

    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                if ([self.notes containsObject:changedObject]) {
                    [self.managedObjectContext refreshObject:self mergeChanges:YES];
                    return;
                }
            }
        }
    }

//    if (changedObjects.count == 1) {
//        id changedObject = changedObjects.anyObject;
//        if (changedObject == self) {
//            return;
//        }
//        if ([self.notes containsObject:changedObject]) {
//            [self.managedObjectContext refreshObject:self mergeChanges:YES];
//            return;
//        }
//        
//    }
    
    changedObjects = notification.userInfo[NSUpdatedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if (changedObject == self) {
                [self.managedObjectContext refreshObject:self mergeChanges:YES];
                return;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                if ([self.notes containsObject:changedObject]) {
                    [self.managedObjectContext refreshObject:self mergeChanges:YES];
                    return;
                }
            }
        }
    }

//    if (changedObjects.count == 1) {
//        id changedObject = changedObjects.anyObject;
//        if (changedObject == self || [self.notes containsObject:changedObject]) {
//            [self.managedObjectContext refreshObject:self mergeChanges:YES];
//            return;
//        }
//        
//    }
    
    changedObjects = notification.userInfo[NSInsertedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                [self.managedObjectContext refreshObject:self mergeChanges:YES];
                return;
            }
        }
    }

//    if (changedObjects.count == 1) {
//        id changedObject = changedObjects.anyObject;
//        if (changedObject == self) {
//            return;
//        }
//        
//        [self.managedObjectContext refreshObject:self mergeChanges:YES];
//        
//        return;
//        
//    }
    
    changedObjects = notification.userInfo[NSDeletedObjectsKey];
    
    if (changedObjects.count > 0) {
        for (id changedObject in changedObjects) {
            if ([changedObject isKindOfClass:[NPDocumentPreference class]]) {
                continue;
            }
            if ([changedObject isKindOfClass:[NPNote class]]) {
                [self.managedObjectContext refreshObject:self mergeChanges:YES];
                return;
            }
        }
    }

//    if (changedObjects.count == 1) {
//        id changedObject = changedObjects.anyObject;
//        if (changedObject == self) {
//            return;
//        }
//        
//        [self.managedObjectContext refreshObject:self mergeChanges:YES];
//        
//        return;
//        
//    }
    
}

- (NSImage *)categoryIcon
{
    
    static NSImage *categoryIcon;
    static NSImage *categoryAllIcon;
    static NSImage *categorySmartIcon;
    
    if (!categoryIcon) {
        categoryIcon = CATEGORY_ICON;
    }
    if (!categoryAllIcon) {
        categoryAllIcon = CATEGORY_ALL_ICON;
    }
    if (!categorySmartIcon) {
        categorySmartIcon = CATEGORY_SMART_ICON;
    }
    
//    if (self.position.integerValue == -1) {
//        return categoryAllIcon;
//    }
    
    NSString *identifier = self.categoryID;
    
    if (!identifier) {     //([self.identifier isEqualToString:kCategoryIdentifier]) {
        return categoryIcon;
    }

    if ([identifier isEqualToString:kAllNotesCategoryIdentifier]) {
        return categoryAllIcon;
    }
    
    if ([identifier isEqualToString:kRecentNotesCategoryIdentifier]) {
        return categorySmartIcon;
    }

    if ([identifier isEqualToString:kNoCategoryIdentifier]) {
        return categorySmartIcon;
    }

    return categoryIcon;
    
}

- (BOOL)fixedCategory{

    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"identifier IN %@", self.fixedCategoryIdentifiers];
    
    return [predicate evaluateWithObject:self];

}

- (BOOL)editable
{

//    if (self.position.integerValue < 0) {
//        return NO;
//    }
    
    return ![self fixedCategory];
    
//    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"identifier IN %@", self.fixedCategoryIdentifiers];
//    
//    if ([predicate evaluateWithObject:self]) {
//        return NO;
//    }
//    
//    return YES;
    
}

- (NSString *)identifier
{

    NSString *identifier = self.categoryID;
    
//    if ([self isKindOfClass:[NPCalculatedCategory class]]) {
//        return [(NPCalculatedCategory *)self categoryID];
//    }

    if (!identifier) {
        identifier = kCategoryIdentifier;
    }
    
    return identifier;
    
}

- (NSArray *)fixedCategoryIdentifiers
{
    
    return @[kAllNotesCategoryIdentifier, kRecentNotesCategoryIdentifier, kNoCategoryIdentifier];
    
}

@end
