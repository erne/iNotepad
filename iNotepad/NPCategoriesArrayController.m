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
    Category *allNotesCategory = [[Category alloc] initWithEntity:entity insertIntoManagedObjectContext:nil];
    allNotesCategory.categoryName = NSLocalizedString(@"All Notes", @"All Notes");
    allNotesCategory.position = @(-1);
    
    NSFetchRequest *fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
    if (allNotesArray && allNotesArray.count > 0) {
        [allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
    } else {
        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
    }
    
    NSMutableArray *tempArray = [allCategoriesArray mutableCopy];
    [tempArray addObject:allNotesCategory];
    allCategoriesArray = [NSArray arrayWithArray:tempArray];
    
    [self setContent:allCategoriesArray];
    
    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];
    
}

//- (void)rearrangeObjects
//{
//    
//    NSLog(@"rearranging categories");
//    
//    
//    
//    [super rearrangeObjects];
//
//}

@end
