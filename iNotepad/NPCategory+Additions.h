//
//  NPCategory+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPCategory.h"

@interface NPCategory (Additions)

+ (NSString *)entityName;

+ (NSArray *)categoriesInPositions:(NSArray *)positions
            inManagedObjectContext:(NSManagedObjectContext *)context;

- (void)contextChanged:(NSNotification *)notification;
- (BOOL)isAffectedByContextChange:(NSNotification *)notification;

- (NSImage *)categoryIcon;
- (BOOL)fixedCategory;
- (BOOL)editable;
- (NSString *)identifier;
- (NSArray *)fixedCategoryIdentifiers;

@end
