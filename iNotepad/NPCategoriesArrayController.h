//
//  NPCategoriesArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 24-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPManagedObjectsArrayController.h"

@class Category;

@interface NPCategoriesArrayController : NPManagedObjectsArrayController

extern NSString * const kAllNotesCategoryIdentifier;

@property (strong, nonatomic) Category *allNotesCategory;

@end
