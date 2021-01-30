//
//  NPCategory+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPCategory+Additions.h"
#import "NPFetchedNotesCategory.h"
#import "NPNote+Additions.h"
#import "NPCalculatedCategory.h"
#import "NPDocumentPreference.h"
#import "NPDocumentController.h"

#define CATEGORY_ICON [NSImage imageNamed:@"tagIcon"]  //[NSImage imageNamed:@"categoryIcon"]
#define CATEGORY_ALL_ICON [NSImage imageNamed:@"allTagsIconTemplate"]   // [NSImage imageNamed:@"categoryAll"]
#define CATEGORY_SMART_ICON [NSImage imageNamed:NSImageNameSmartBadgeTemplate] //NSImageNameActionTemplate]   // [NSImage imageNamed:@"categorySmart"]

@implementation NPCategory (Additions)

+ (NSString *)entityName
{
    
    return @"Category";
    
}

+ (NSArray *)builtInCategoryIdentifiers
{
    
    return @[kAllNotesCategoryIdentifier, kRecentNotesCategoryIdentifier, kNoCategoryIdentifier];
    
}

- (NSImage *)categoryIcon
{
    
    // create once a static instance of the appropriate icon images
    static NSImage *categoryIcon;
    static NSImage *categoryAllIcon;
    static NSImage *categorySmartIcon;
    
    if (!categoryIcon) {
        categoryIcon = CATEGORY_ICON;
    }
    if (!categoryAllIcon) {
        categoryAllIcon = CATEGORY_ALL_ICON;
    }
    if (!categorySmartIcon) {
        categorySmartIcon = CATEGORY_SMART_ICON;
    }
    
    NSString *identifier = self.categoryID;
    
    if (!identifier) {
        // currently ordinary categories have no ID set
        return categoryIcon;
    }

    if ([identifier isEqualToString:kAllNotesCategoryIdentifier]) {
        return categoryAllIcon;
    }
    
    if ([identifier isEqualToString:kRecentNotesCategoryIdentifier]) {
        return categorySmartIcon;
    }

    if ([identifier isEqualToString:kNoCategoryIdentifier]) {
        return categorySmartIcon;
    }

    return categoryIcon;
    
}

- (BOOL)isBuiltInCategory{

    // we're a built-in category if our identifier is in the builtInCategoryIdentifiers array list
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"identifier IN %@", [[self class] builtInCategoryIdentifiers]];
    
    return [predicate evaluateWithObject:self];

}

- (BOOL)isUserCategory
{
    
    return ![self isBuiltInCategory];
    
}

- (BOOL)isPlainCategory
{
    
    return [self isMemberOfClass:[NPCategory class]];
    
}

- (BOOL)isFetchedNotesCategory
{
    
    return [self isKindOfClass:[NPFetchedNotesCategory class]];
    
}

- (BOOL)editable
{
    
#ifdef REG_REQUIRED
    NPDocumentController * controller = (NPDocumentController *)[NSApp delegate];
    if (!controller.isCool) {
        return NO;
    }
#endif
    
    // built-in categories are not editable
    return ![self isBuiltInCategory];
    
}

- (NSString *)identifier
{

    // fetched categories have an ID assigned when created
    NSString *identifier = self.categoryID;

    if (!identifier) {
        // ordinary categories have no ID assigned, so return a standard one
        identifier = kCategoryIdentifier;
    }
    
    return identifier;
    
}

@end
