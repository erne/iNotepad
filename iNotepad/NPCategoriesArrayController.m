//
//  NPCategoriesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArrayController.h"
#import "Category+Additions.h"
#import "NPCategoriesArraySortDescriptor.h"

@implementation NPCategoriesArrayController

NSString * const kAllNotesCategoryIdentifier = @"AllNotesCategory";

- (void)prepareContent
{
    
    NSManagedObjectModel *model = [NSManagedObjectModel mergedModelFromBundles:nil];
    NSFetchRequest *fetchAllCategories = [model fetchRequestTemplateForName:@"FetchAllCategories"];
    NSError *error;
    NSArray *allCategoriesArray = [self.managedObjectContext executeFetchRequest:fetchAllCategories error:&error];
    if (!allCategoriesArray) {
        NSLog(@"Error fetching all categories: %@", error.localizedDescription);
    }

    
    
    NSEntityDescription *entity = [[model entitiesByName] objectForKey:@"Category"];
    self.allNotesCategory = [[Category alloc] initWithEntity:entity insertIntoManagedObjectContext:nil];
    self.allNotesCategory.categoryName = NSLocalizedString(@"All Notes", @"All Notes");
    self.allNotesCategory.position = @(-1);
    
    NSFetchRequest *fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
    if (allNotesArray && allNotesArray.count > 0) {
        [self.allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
    } else {
        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
    }
    
    NSMutableArray *tempArray = [allCategoriesArray mutableCopy];
    [tempArray addObject:self.allNotesCategory];
    allCategoriesArray = [NSArray arrayWithArray:tempArray];
    
    [self setContent:allCategoriesArray];
    
    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];

}

- (NSArray *)selectedObjectsIDURIRepresentations
{
    
    NSArray *selectedObjects = self.selectedObjects;
    NSMutableArray *IDURIs = [NSMutableArray arrayWithCapacity:selectedObjects.count];
    for (NSManagedObject *obj in selectedObjects) {
        if ([obj isEqual:self.allNotesCategory]) {
            [IDURIs addObject:kAllNotesCategoryIdentifier];
        } else {
            [IDURIs addObject:obj.objectID.URIRepresentation];            
        }
    }
    
    // make sure to return an immutable array
    return [NSArray arrayWithArray:IDURIs];   
    
}

@end
