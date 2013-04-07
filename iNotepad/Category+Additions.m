//
//  Category+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Category+Additions.h"

#define CATEGORY_ICON [NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"categoryAll"]

@implementation Category (Additions)

+ (NSArray *)categoriesInPositions:(NSArray *)positions
            inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // the object to return
    NSArray *categories = nil;
    
    NSFetchRequest *prefRequest = [NSFetchRequest fetchRequestWithEntityName:@"Category"];
    NSPredicate *prefPredicate = [NSPredicate predicateWithFormat:@"position in %@", positions];
    [prefRequest setPredicate:prefPredicate];
    
    NSError *error = nil;
    categories = [context executeFetchRequest:prefRequest error:&error];
    if (!categories) {
        NSLog(@"Error on fetching categories in positions %@. Error: %@", positions, error);
    }
    
    return categories;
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

    if (self.position.integerValue < 0) {
        return NO;
    }
    
    return YES;
    
}

@end
