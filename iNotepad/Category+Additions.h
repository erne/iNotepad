//
//  Category+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "Category.h"

@interface Category (Additions)

+ (NSString *)entityName;

+ (NSArray *)categoriesInPositions:(NSArray *)positions
            inManagedObjectContext:(NSManagedObjectContext *)context;

- (NSImage *)categoryIcon;
- (BOOL)editable;
- (id)identifier;

@end
