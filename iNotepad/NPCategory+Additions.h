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
 * @function isBuiltInCategory
 *
 * @abstract
 *
 * Returns YES if this is a built-in category.
 *
 * @discussion
 *
 * Built-in categories are defined by the application and their Note objects are fetched via predicate.
 *
 * Currently we have 3 built-in categories:
 *
 * "All Notes" shows all notes in the store.
 *
 * "Recent Notes" shows the recently modified notes.
 *
 * "No Category" shows the notes which have no related user category.
 *
 */
- (BOOL)isBuiltInCategory;

/*!
 Returns YES if this is a user defined category. User defined categories Note objects are either plain relationship or fetched via predicate.
 */
- (BOOL)isUserCategory;

/*!
 Returns YES if this is a plain category. Plain categories are user defined categories with plain relationship to Note objects.
 */
- (BOOL)isPlainCategory;

/*!
 Returns YES if this is a FetchedNotes category. FetchedNotes categories are those whose Note objects are fetched via predicate.
 */
- (BOOL)isFetchedNotesCategory;

/*!
 Returns YES if this category is user editable.
 */
- (BOOL)editable;

/*!
 Returns the identifier for this category
 */
- (NSString *)identifier;

@end
