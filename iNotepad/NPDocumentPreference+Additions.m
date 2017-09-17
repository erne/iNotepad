//
//  NPDocumentPreference+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 07-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPDocumentPreference+Additions.h"

@interface NPDocumentPreference (Private)

/*!
 Class utility method to retrieve a preference object from document preferences.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The NPDocumentPreference object stored into document preferences.
 */
+ (NPDocumentPreference *)fetchPrefForType:(NSString *)prefType
                                  withName:(NSString *)prefName
                            createIfNeeded:(BOOL)createIfNeeded
                    inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Private class utility method to store a value into a document preference object.
 @param value
 The value to store into document preferences.
 @param key
 The key string identifying the attribute property into which to store the value.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 */
+ (void)setPrefValue:(id)value 
              forKey:(NSString *)key 
             andType:(NSString *)prefType 
            withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

/*!
 Private class utility method to retrieve a value from a document preference object.
 @param key
 The key string identifying the attribute property into which the wanted value is stored.
 @param prefType
 A string identifying the type of the preference.
 @param prefName
 A string identifying the name of the preference.
 @param defaultValue
 A default value which will be returned if no matching preference object is found.
 @param context
 The managed object context into which operate, this parameter must not be nil.
 @result
 The value stored into document preferences.
 */
+ (id)prefValueForKey:(NSString *)key
              andType:(NSString *)prefType 
             withName:(NSString *)prefName 
         defaultValue:(id)defaultValue 
inManagedObjectContext:(NSManagedObjectContext *)context;

@end

@implementation NPDocumentPreference (Additions)

#pragma mark - Private methods

// fetch the appropriate preference object
+ (NPDocumentPreference *)fetchPrefForType:(NSString *)prefType
                                  withName:(NSString *)prefName
                            createIfNeeded:(BOOL)create
                    inManagedObjectContext:(NSManagedObjectContext *)context
{

    // the object to return
    NPDocumentPreference *docPref = nil;
    
    // set up the fetch request
    NSFetchRequest *prefRequest = [NSFetchRequest fetchRequestWithEntityName:@"DocumentPreference"];
    NSPredicate *prefPredicate = [NSPredicate predicateWithFormat:@"prefType = %@ AND prefName =  %@", prefType, prefName];
    [prefRequest setPredicate:prefPredicate];
    
    // execute the fetch request
    NSError * __autoreleasing error = nil;
    NSArray *prefArray = [context executeFetchRequest:prefRequest error:&error];
    if (!prefArray) {
        // something wrong
        NSLog(@"Error on fetching prefType %@ with name %@:%@", prefType, prefName, error);
    } else {
        if (prefArray.count == 0) {
            if (create) {
                // no matching preference object, create new one
                docPref = [NSEntityDescription insertNewObjectForEntityForName:@"DocumentPreference"
                                                        inManagedObjectContext:context];
                docPref.prefType = prefType;
                docPref.prefName = prefName;
            }
        } else {
            // should be only one match, so pick the first one
            docPref = [prefArray objectAtIndex:0];
        }
    }
 
    return docPref;
    
}

// set a value into the appropriate preference object
+ (void)setPrefValue:(id)value 
              forKey:(NSString *)key 
             andType:(NSString *)prefType 
            withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // first get the appropriate preference object
    NPDocumentPreference *docPref = [NPDocumentPreference fetchPrefForType:prefType
                                                                  withName:prefName
                                                            createIfNeeded:YES
                                                    inManagedObjectContext:context];
    
    // no need to disable undo since preferences use their own managed object context which has no undo
//    [context processPendingChanges];
//    [context.undoManager disableUndoRegistration];
    
    // now set the value
    [docPref setValue:value forKey:key];
    
//    [context processPendingChanges];
//    [context.undoManager enableUndoRegistration];
    
}

// get a value from the appropriate preference object
+ (id)prefValueForKey:(NSString *)key
              andType:(NSString *)prefType 
             withName:(NSString *)prefName 
         defaultValue:(id)defaultValue 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // first get the appropriate preference object
    NPDocumentPreference *docPref = [NPDocumentPreference fetchPrefForType:prefType
                                                                  withName:prefName
                                                            createIfNeeded:NO
                                                    inManagedObjectContext:context];
    
    // now get the value
    id value = [docPref valueForKey:key];
    
    if (!value) {
        // no matching value stored yet, return the requested default
        value = defaultValue;
    }
    
    return value;
    
}

#pragma mark - Public methods

// set a string preference
+ (void)setPrefString:(NSString *)stringValue
              forType:(NSString *)prefType 
             withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // make sure at least an empty string gets stored, why not allow for a nil string?
    [NPDocumentPreference setPrefValue:(stringValue ? stringValue : @"")
                              forKey:@"prefString"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];

}

// get a string preference
+ (NSString *)prefStringForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(NSString *)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [NPDocumentPreference prefValueForKey:@"prefString"
                                       andType:prefType
                                      withName:prefName
                                  defaultValue:defaultValue
                        inManagedObjectContext:context];
    
}

// set an integer preference
+ (void)setPrefInteger:(NSInteger)integerValue
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [NPDocumentPreference setPrefValue:@(integerValue)
                              forKey:@"prefInteger"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
    
}

// get an integer preference
+ (NSInteger)prefIntegerForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(NSInteger)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [[NPDocumentPreference prefValueForKey:@"prefInteger"
                                        andType:prefType
                                       withName:prefName
                                   defaultValue:@(defaultValue)
                         inManagedObjectContext:context] integerValue];
    
}

// set a boolean preference
+ (void)setPrefBoolean:(BOOL)booleanValue
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [NPDocumentPreference setPrefValue:@(booleanValue)
                              forKey:@"prefBoolean"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

// get a boolean preference
+ (BOOL)prefBooleanForType:(NSString *)prefType
                       withName:(NSString *)prefName 
                   defaultValue:(BOOL)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [[NPDocumentPreference prefValueForKey:@"prefBoolean"
                                        andType:prefType
                                       withName:prefName
                                   defaultValue:@(defaultValue)
                         inManagedObjectContext:context] boolValue];
    
}

// set an image preference
+ (void)setPrefPict:(NSImage *)pictValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    // store the tiff representation of the image
    [NPDocumentPreference setPrefValue:pictValue.TIFFRepresentation
                              forKey:@"prefPict"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

// get an image preference
+ (NSImage *)prefPictForType:(NSString *)prefType
                    withName:(NSString *)prefName 
                defaultValue:(NSImage *)defaultValue
      inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NSImage *pictValue = nil;
    
    // get the NSData tiff representation of the image
    NSData *pictData = [NPDocumentPreference prefValueForKey:@"prefPict"
                                                   andType:prefType
                                                  withName:prefName
                                              defaultValue:nil
                                    inManagedObjectContext:context];
    
    if (pictData) {
        // we got tiff data, use them to create the image
        pictValue = [[NSImage alloc] initWithData:pictData];
    } 
    
    if (!pictValue) {
        // no image found, return the requested default
        pictValue = defaultValue;
    }
    
    return pictValue;
    
}

// set a data preference
+ (void)setPrefBlob:(NSData *)blobValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [NPDocumentPreference setPrefValue:blobValue
                              forKey:@"prefBlob"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

// get a data preference
+ (NSData *)prefBlobForType:(NSString *)prefType
                   withName:(NSString *)prefName 
               defaultValue:(NSData *)defaultValue 
     inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [NPDocumentPreference prefValueForKey:@"prefBlob"
                                       andType:prefType
                                      withName:prefName
                                  defaultValue:defaultValue
                        inManagedObjectContext:context];
    
}

@end
