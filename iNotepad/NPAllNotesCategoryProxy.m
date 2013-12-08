//
//  NPAllNotesCategoryProxy.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPAllNotesCategoryProxy.h"
#import "NPNote.h"

//#import "Category+Additions.h"

#define CATEGORY_ICON [NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"categoryAll"]

@interface NPAllNotesCategoryProxy ()

@property (nonatomic, strong) NSDictionary *categoryDictionary;
@property (nonatomic, strong) NSManagedObjectContext *managedObjectContext;

- (NSSet *)fetchAllnotes;

//- (Category *)category;
- (void)contextChanged:(NSNotification *)notification;

@end

@implementation NPAllNotesCategoryProxy

- (id)initWithDictionary:(NSDictionary *)categoryDictionary
  inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NSAssert(categoryDictionary, @"NPCategoryProxy cannot be inited with nil object");
    NSAssert(context, @"NPCategoryProxy cannot be inited with nil context");
    
    self = [super init];
    
    if (self) {
        self.categoryDictionary = categoryDictionary;
        self.managedObjectContext = context;
        self.notes = [self fetchAllnotes];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(contextChanged:)
                                                     name:NSManagedObjectContextObjectsDidChangeNotification
                                                   object:self.managedObjectContext];
    }
    
    return self;
    
}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:NSManagedObjectContextObjectsDidChangeNotification
                                                  object:self.managedObjectContext];
    
}

- (void)contextChanged:(NSNotification *)notification
{
    
//    [self didChangeValueForKey:@"Notes"];
    
    NSDictionary *info = notification.userInfo;
    
    if ([info.allKeys containsObject:NSInsertedObjectsKey]) {
        NSSet *insertedObjects = info[NSInsertedObjectsKey];
        if ([insertedObjects.anyObject isKindOfClass:[NPNote class]]) {
            [self addNotes:insertedObjects];
        }
    }
 
    if ([info.allKeys containsObject:NSDeletedObjectsKey]) {
        NSSet *deletedObjects = info[NSDeletedObjectsKey];
        if ([deletedObjects.anyObject isKindOfClass:[NPNote class]]) {
            [self removeNotes:deletedObjects];
        }
    }

}

//- (Category *)category
//{
//    
//    if ([self.categoryDictionary isKindOfClass:[Category class]]) {
//        return (Category *)self.categoryDictionary;
//    }
//    
//    return nil;
//    
//}

- (NSString *)categoryName
{
    
    return self.categoryDictionary[@"categoryName"];
    
}

- (void)setCategoryName:(NSString *)categoryName
{
    
//    do nothing, categoryDictionary is read only
//    [self.categoryDictionary setValue:categoryName forKey:@"categoryName"];
    
}

- (NSNumber *)position
{
    
    return self.categoryDictionary[@"position"];
    
}

- (void)setPosition:(NSNumber *)position
{
    
//    do nothing, categoryDictionary is read only
//    [self.categoryDictionary setValue:position forKey:@"position"];
    
}

- (NSSet *)fetchAllnotes
{
    
//    if (self.position.integerValue == -1) {
    
//    NSManagedObjectContext *context = self.categoryDictionary[@"managedObjectContext"];
//    
//    if (!context) {
//        NSLog(@"No managedObjectContext key in NPAllNotesCategoryProxy instance: %@", self);
//        return nil;
//    }
    
//    NSError *error;
//    if (![self.managedObjectContext save:&error]){
//        NSLog(@"error saving context: %@", error.localizedDescription);
//    }
    
    static NSManagedObjectModel *model;
    static NSFetchRequest *fetchAllNotes;
    
    if (!model) {
        model = [NSManagedObjectModel mergedModelFromBundles:nil];
    }
    if (!fetchAllNotes) {
        fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
    }
    
    NSError * __autoreleasing error;
    NSArray *allNotesArray = [self.managedObjectContext executeFetchRequest:fetchAllNotes error:&error];
    if (!allNotesArray) {
        NSLog(@"Error fetching all notes: %@", error.localizedDescription);
    }

    return [NSSet setWithArray:allNotesArray];
    
//    }
//
//    return [self.categoryProxy valueForKey:@"notes"];
    
}

//- (void)setNotes:(NSSet *)notes
//{
//    
////    do nothing, categoryDictionary is read only
////    [self.categoryProxy setValue:notes forKey:@"notes"];
//    
//}

// core data accessors
- (void)addNotesObject:(NSManagedObject *)value
{
    
    NSMutableSet *notes = [self.notes mutableCopy];
    [notes addObject:value];
    self.notes = notes;

    //    do nothing, categoryDictionary is read only
//    if ([self.categoryDictionary respondsToSelector:@selector(addNotesObject:)]) {
//        [self.categoryDictionary addNotesObject:value];
//    }
    
}
- (void)removeNotesObject:(NSManagedObject *)value
{
    
    NSMutableSet *notes = [self.notes mutableCopy];
    [notes removeObject:value];
    self.notes = notes;
    
//    do nothing, categoryDictionary is read only
//    if ([self.categoryDictionary respondsToSelector:@selector(removeNotesObject:)]) {
//        [self.categoryDictionary removeNotesObject:value];
//    }
    
}
- (void)addNotes:(NSSet *)values
{
    
    self.notes = [self.notes setByAddingObjectsFromSet:values];
    
//    do nothing, categoryDictionary is read only
//    if ([self.categoryDictionary respondsToSelector:@selector(addNotes:)]) {
//        [self.categoryDictionary addNotes:values];
//    }
    
}
- (void)removeNotes:(NSSet *)values
{

    NSMutableSet *notes = [self.notes mutableCopy];
    [notes minusSet:values];
    self.notes = notes;

//    do nothing, categoryDictionary is read only
//    if ([self.categoryDictionary respondsToSelector:@selector(removeNotes:)]) {
//        [self.categoryDictionary removeNotes:values];
//    }
    
}

- (NSImage *)categoryIcon
{
    
//    static NSImage *categoryIcon;
//    static NSImage *categoryAllIcon;
//    
//    if (!categoryIcon) {
//        categoryIcon = CATEGORY_ICON;
//    }
//    if (!categoryAllIcon) {
//        categoryAllIcon = CATEGORY_ICON;
//    }
    
    if (self.position.integerValue == -1) {
        return CATEGORY_ALL_ICON;
    }
    
    return CATEGORY_ICON;
    
}

- (BOOL)editable
{
    
//    if (self.position.integerValue == -1) {
//        
//        return NO;
//        
//    }
    
    return NO;
    
    //    if ([self.categoryProxy isKindOfClass:[Category class]]) {
    //        return [(Category *)self.categoryProxy editable];
    //    }
    //
    //    return NO;
    
}

- (id)identifier
{
    
    return self.categoryDictionary[@"identifier"];
    
//    if (self.position.integerValue == -1) {
//        
//        return kAllNotesCategoryIdentifier;
//        
//    }
//    
//    return self.category.objectID.URIRepresentation;
    
}

@end