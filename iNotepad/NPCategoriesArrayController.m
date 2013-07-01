//
//  NPCategoriesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesArrayController.h"
#import "NPCategoriesArraySortDescriptor.h"

@interface NPCategoriesArrayController ()

- (BOOL)isCategoryAtIndex:(NSInteger)index;

@property BOOL allNotesCategoryWasSelected;

@end

@implementation NPCategoriesArrayController

NSString * const kAllNotesCategoryIdentifier = @"AllNotesCategory";

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {
        // observe selection
        [self addObserver:self
               forKeyPath:@"selectionIndexes"
                  options:NSKeyValueObservingOptionNew
                  context:NULL];
    }
    
    return self;
    
}

- (void)dealloc
{
    
    [self removeObserver:self
              forKeyPath:@"selectionIndexes"];
    
}

- (void)awakeFromNib
{
    
    [super awakeFromNib];

    [self.tableView registerForDraggedTypes:@[kRowIndexesDataType]];
//    [self.tableView registerForDraggedTypes:[NSArray arrayWithObject:kRowIndexesDataType]];

}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if ([keyPath isEqualToString:@"selectionIndexes"]) {
        if ([self.selectionIndexes containsIndex:0]) {
            self.allNotesCategoryWasSelected = YES;
            [self updateAllNotesCategory];
        }
//        else if (self.allNotesCategoryWasSelected) {
//            self.allNotesCategory.notes = nil;
//            self.allNotesCategoryWasSelected = NO;            
//        }
    }
    
}

- (void)updateAllNotesCategory{
 
    static NSManagedObjectModel *model;
    static NSFetchRequest *fetchAllNotes;

    if (!model) {
        model = [NSManagedObjectModel mergedModelFromBundles:nil];
    }
    if (!fetchAllNotes) {
        fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
    }
    
    // clear relations
    [self.allNotesCategory removeNotes:self.allNotesCategory.notes];
    
    NSError *error;
    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
    if (allNotesArray && allNotesArray.count > 0) {
        [self.allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
    } else {
        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
    }   
    
}

- (void)prepareContent
{
    
    NSManagedObjectModel *model = [NSManagedObjectModel mergedModelFromBundles:nil];
    NSFetchRequest *fetchAllCategories = [model fetchRequestTemplateForName:@"FetchAllCategories"];
    NSError *error;
    NSArray *allCategoriesArray = [self.managedObjectContext executeFetchRequest:fetchAllCategories error:&error];
    if (!allCategoriesArray) {
        NSLog(@"Error fetching all categories: %@", error.localizedDescription);
    }
    
    NSEntityDescription *entity = [[model entitiesByName] objectForKey:[Category entityName]];
    self.allNotesCategory = [[Category alloc] initWithEntity:entity insertIntoManagedObjectContext:nil];
    self.allNotesCategory.categoryName = NSLocalizedString(@"All Notes", @"All Notes");
    self.allNotesCategory.position = @(-1);
    
//    NSFetchRequest *fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
//    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
//    if (allNotesArray && allNotesArray.count > 0) {
//        [self.allNotesCategory addNotes:[NSSet setWithArray:allNotesArray]];
//    } else {
//        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
//    }
    
    NSMutableArray *tempArray = [allCategoriesArray mutableCopy];
    [tempArray addObject:self.allNotesCategory];
    allCategoriesArray = [NSArray arrayWithArray:tempArray];
    
    [self setContent:allCategoriesArray];
    
    NPCategoriesArraySortDescriptor *categoriesArraySortDescriptor = [NPCategoriesArraySortDescriptor sortDescriptorWithKey:@"position" ascending:YES];
    NSSortDescriptor *categoriesArraySortDescriptor2 = [NSSortDescriptor sortDescriptorWithKey:@"categoryName" ascending:YES selector:@selector(localizedCaseInsensitiveCompare:)];
    [self setSortDescriptors:@[categoriesArraySortDescriptor, categoriesArraySortDescriptor2]];

}

- (void)rearrangeObjects
{
    
    NSArray *selectedObjects = self.selectedObjects;
    
    [super rearrangeObjects];
    
    [self setSelectedObjects:selectedObjects];
    
}

- (BOOL)isCategoryAtIndex:(NSInteger)index
{
    
    return (self.arrangedObjects[index] != self.allNotesCategory);
    
}

#pragma mark - public methods

- (BOOL)categorySelected
{
    
    return ![self.selectedObjects containsObject:self.allNotesCategory];
    
}

- (NSString *)selectedcategoryNames
{
    
    NSMutableArray *categoryNames = [NSMutableArray arrayWithCapacity:self.selectedObjects.count];
    
    for (Category *category in self.selectedObjects) {
        [categoryNames addObject:category.categoryName];
    }
    
    return [categoryNames componentsJoinedByString:@", "];
    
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

- (BOOL)setSelectionIndexes:(NSIndexSet *)indexes
{
    
    return [super setSelectionIndexes:indexes];
    
}

@end
