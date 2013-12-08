//
//  NPCategoryProxy.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoryProxy.h"
#import "NPCategory+Additions.h"

#define CATEGORY_ICON [NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"categoryAll"]

@interface NPCategoryProxy ()

@property (nonatomic, strong) id categoryProxy;

- (NPCategory *)category;

@end

@implementation NPCategoryProxy

- (id)initWithCategory:(id)category
{
    
    NSAssert(category, @"NPCategoryProxy cannot be inited with nil object");
    
    self = [super init];
    
    if (self) {
        self.categoryProxy = category;
    }

    return self;
    
}

- (NPCategory *)category
{
    
    if ([self.categoryProxy isKindOfClass:[NPCategory class]]) {
        return (NPCategory *)self.categoryProxy;
    }
    
    return nil;

}

- (NSString *)categoryName
{
    
    return [self.categoryProxy valueForKey:@"categoryName"];
    
}

- (void)setCategoryName:(NSString *)categoryName
{
    
    [self.categoryProxy setValue:categoryName forKey:@"categoryName"];
    
}

- (NSNumber *)position
{
    
    return [self.categoryProxy valueForKey:@"position"];
    
}

- (void)setPosition:(NSNumber *)position
{
    
    [self.categoryProxy setValue:position forKey:@"position"];
    
}

- (NSSet *)notes
{
    
    if (self.position.integerValue == -1) {

        NSManagedObjectContext *context = [self.categoryProxy valueForKey:@"managedObjectContext"];
        
        if (!context) {
            NSLog(@"No managedObjectContext key in NPAllNotesCategoryProxy");
            return nil;
        }
        
        static NSManagedObjectModel *model;
        static NSFetchRequest *fetchAllNotes;
        
        if (!model) {
            model = [NSManagedObjectModel mergedModelFromBundles:nil];
        }
        if (!fetchAllNotes) {
            fetchAllNotes = [model fetchRequestTemplateForName:@"FetchAllNotes"];
        }
        
        NSError * __autoreleasing error;
        NSArray *allNotesArray = [context executeFetchRequest:fetchAllNotes error:&error];
        if (!allNotesArray) {
            NSLog(@"Error fetching all notes: %@", error.localizedDescription);
        }
        
        return [NSSet setWithArray:allNotesArray];

    }
   
    return [self.categoryProxy valueForKey:@"notes"];
    
}

- (void)setNotes:(NSSet *)notes
{
    
    [self.categoryProxy setValue:notes forKey:@"notes"];
    
}

// core data accessors
- (void)addNotesObject:(NPNote *)value
{
    
    if ([self.categoryProxy respondsToSelector:@selector(addNotesObject:)]) {
        [self.categoryProxy addNotesObject:value];
    }

}
- (void)removeNotesObject:(NPNote *)value
{
    
    if ([self.categoryProxy respondsToSelector:@selector(removeNotesObject:)]) {
        [self.categoryProxy removeNotesObject:value];
    }

}
- (void)addNotes:(NSSet *)values
{
    
    if ([self.categoryProxy respondsToSelector:@selector(addNotes:)]) {
        [self.categoryProxy addNotes:values];
    }

}
- (void)removeNotes:(NSSet *)values
{
    
    if ([self.categoryProxy respondsToSelector:@selector(removeNotes:)]) {
        [self.categoryProxy removeNotes:values];
    }
    
}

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

    if (self.position.integerValue == -1) {
        
        return NO;
        
    }
    
    return YES;

//    if ([self.categoryProxy isKindOfClass:[Category class]]) {
//        return [(Category *)self.categoryProxy editable];
//    }
//    
//    return NO;
    
}

- (id)identifier
{

    if (self.position.integerValue == -1) {
        
        return kAllNotesCategoryIdentifier;
        
    }
    
    return self.category.objectID.URIRepresentation;

}

@end
