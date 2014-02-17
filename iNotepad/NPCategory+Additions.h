//
//  NPCategory+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 06-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPCategory.h"

/*!
 @category NPCategory (Additions)
 
 Useful additions to the NPCategory managed object subclass.
 */
@interface NPCategory (Additions)

/*!
 returns the name of the entity represented by this managed object.
 */
+ (NSString *)entityName;
/*!
 returns an array of string identifiers for the built-in fetched categories.
 */
+ (NSArray *)builtInCategoryIdentifiers;

/*!
 returns an icon appropriate for the category.
*/
- (NSImage *)categoryIcon;
/*!
 Returns YES if this category is a built-in fetched category.
*/
- (BOOL)isBuiltInCategory;
/*!
 Returns YES if this category is user editable.
 */
- (BOOL)editable;
/*!
 Returns the identifier for this category
 */
- (NSString *)identifier;

@end
