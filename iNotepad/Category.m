//
//  Category.m
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Category.h"
#import "Note.h"


@implementation Category

@dynamic categoryName;
@dynamic position;
@dynamic notes;

- (void)setCategoryName:(NSString *)categoryName
{
    
    
    [self willChangeValueForKey:@"categoryName"];
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Change Category Name", @"Undo Change Category Name")];
    [self setPrimitiveValue:categoryName forKey:@"categoryName"];
    [self didChangeValueForKey:@"categoryName"];
    
}

@end
