//
//  NPDocumentPreference+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 07-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPDocumentPreference.h"

/*!
 @category NPDocumentPreference (Additions)
 
 Useful additions to the NPDocumentPreference managed object subclass.
 */
@interface NPDocumentPreference (Additions)

/*!
 Class utility method to store a string value into document preferences.
 @param stringValue
 The NSString value to store into document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
*/
+ (void)setPrefString:(NSString *)stringValue 
              forType:(NSString *)prefType 
             withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to retrieve a string value from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The NSString value stored into document preferences.
 */
+ (NSString *)prefStringForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(NSString *)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to store an integer value into document preferences.
 @param integerValue
 The NSInteger value to store into document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 */
+ (void)setPrefInteger:(NSInteger)integerValue
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to retrieve an integer value from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The NSInteger value stored into document preferences.
 */
+ (NSInteger)prefIntegerForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(NSInteger)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to store a boolean value into document preferences.
 @param booleanValue
 The BOOL value to store into document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 */
+ (void)setPrefBoolean:(BOOL)booleanValue
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to retrieve a boolean value from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The BOOL value stored into document preferences.
 */
+ (BOOL)prefBooleanForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(BOOL)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to store an image value into document preferences.
 @param pictValue
 The NSImage value to store into document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 */
+ (void)setPrefPict:(NSImage *)pictValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to retrieve an image value from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The NSImage value stored into document preferences.
 */
+ (NSImage *)prefPictForType:(NSString *)prefType
                    withName:(NSString *)prefName 
                defaultValue:(NSImage *)defaultValue 
      inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to store a data value into document preferences.
 @param blobValue
 The NSData value to store into document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 */
+ (void)setPrefBlob:(NSData *)blobValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Class utility method to retrieve a data value from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The NSData value stored into document preferences.
 */
+ (NSData *)prefBlobForType:(NSString *)prefType
                   withName:(NSString *)prefName 
               defaultValue:(NSData *)defaultValue 
     inManagedObjectContext:(NSManagedObjectContext *)context;

@end
