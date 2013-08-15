//
//  DocumentPreference+Additions.m
//  Notepad
//
//  Created by Ernesto Giannotta on 07-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "DocumentPreference+Additions.h"

@interface DocumentPreference (Private)

+ (DocumentPreference *)fetchPrefForType:(NSString *)prefType
                                withName:(NSString *)prefName
                  inManagedObjectContext:(NSManagedObjectContext *)context;

+ (void)setPrefValue:(id)value 
              forKey:(NSString *)key 
             andType:(NSString *)prefType 
            withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (id)prefValueForKey:(NSString *)key 
              andType:(NSString *)prefType 
             withName:(NSString *)prefName 
         defaultValue:(id)defaultValue 
inManagedObjectContext:(NSManagedObjectContext *)context;

@end

@implementation DocumentPreference (Additions)

+ (DocumentPreference *)fetchPrefForType:(NSString *)prefType
                                withName:(NSString *)prefName
                  inManagedObjectContext:(NSManagedObjectContext *)context
{

    // the object to return
    DocumentPreference *docPref = nil;
    
    NSFetchRequest *prefRequest = [NSFetchRequest fetchRequestWithEntityName:@"DocumentPreference"];
    NSPredicate *prefPredicate = [NSPredicate predicateWithFormat:@"prefType = %@ AND prefName =  %@", prefType, prefName];
    [prefRequest setPredicate:prefPredicate];
    
    NSError * __autoreleasing error = nil;
    NSArray *prefArray = [context executeFetchRequest:prefRequest error:&error];
    if (!prefArray) {
        NSLog(@"Error on fetching prefType %@ with name %@:%@", prefType, prefName, error);
    } else {
        if (prefArray.count == 0) {
            // create new pref object
            docPref = [NSEntityDescription insertNewObjectForEntityForName:@"DocumentPreference"
                                                    inManagedObjectContext:context];
            docPref.prefType = prefType;
            docPref.prefName = prefName;
        } else {
            // should be only one match
            docPref = [prefArray objectAtIndex:0];
        }
    }
 
    return docPref;
    
}

+ (void)setPrefValue:(id)value 
              forKey:(NSString *)key 
             andType:(NSString *)prefType 
            withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
        
    DocumentPreference *docPref = [DocumentPreference fetchPrefForType:prefType
                                                              withName:prefName
                                                inManagedObjectContext:context];
    
    [context processPendingChanges];
    [context.undoManager disableUndoRegistration];
    
    // now set the value
    [docPref setValue:value forKey:key];
    
    [context processPendingChanges];
    [context.undoManager enableUndoRegistration];
    
}

+ (id)prefValueForKey:(NSString *)key 
              andType:(NSString *)prefType 
             withName:(NSString *)prefName 
         defaultValue:(id)defaultValue 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    DocumentPreference *docPref = [DocumentPreference fetchPrefForType:prefType
                                                              withName:prefName
                                                inManagedObjectContext:context];
    
    // now get the value
    id value = [docPref valueForKey:key];
    
    if (!value) {
        value = defaultValue;
    }
    
    return value;
    
}

+ (void)setPrefString:(NSString *)stringValue
              forType:(NSString *)prefType 
             withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [DocumentPreference setPrefValue:(stringValue ? stringValue : @"")
                              forKey:@"prefString"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];

}

+ (NSString *)prefStringForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(NSString *)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [DocumentPreference prefValueForKey:@"prefString"
                                       andType:prefType
                                      withName:prefName
                                  defaultValue:defaultValue
                        inManagedObjectContext:context];
    
}

+ (void)setPrefInteger:(NSInteger)integerValue
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [DocumentPreference setPrefValue:[NSNumber numberWithInteger:integerValue]
                              forKey:@"prefInteger"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
    
}

+ (NSInteger)prefIntegerForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(NSInteger)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [[DocumentPreference prefValueForKey:@"prefInteger"
                                        andType:prefType
                                       withName:prefName
                                   defaultValue:[NSNumber numberWithInteger:defaultValue]
                         inManagedObjectContext:context] integerValue];
    
}

+ (void)setPrefBoolean:(BOOL)booleanValue 
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [DocumentPreference setPrefValue:[NSNumber numberWithBool:booleanValue]
                              forKey:@"prefBoolean"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

+ (NSInteger)prefBooleanForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(BOOL)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [[DocumentPreference prefValueForKey:@"prefBoolean"
                                        andType:prefType
                                       withName:prefName
                                   defaultValue:[NSNumber numberWithBool:defaultValue]
                         inManagedObjectContext:context] boolValue];
    
}

+ (void)setPrefPict:(NSImage *)pictValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [DocumentPreference setPrefValue:pictValue.TIFFRepresentation
                              forKey:@"prefPict"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

+ (NSImage *)prefPictForType:(NSString *)prefType
                    withName:(NSString *)prefName 
                defaultValue:(NSImage *)defaultValue
      inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    NSImage *pictValue = nil;
    
    NSData *pictData = [DocumentPreference prefValueForKey:@"prefPict"
                                                   andType:prefType
                                                  withName:prefName
                                              defaultValue:nil
                                    inManagedObjectContext:context];
    
    if (pictData) {
        pictValue = [[NSImage alloc] initWithData:pictData];
    } 
    
    if (!pictValue) {
        pictValue = defaultValue;
    }
    
    return pictValue;
    
}

+ (void)setPrefBlob:(NSData *)blobValue 
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    [DocumentPreference setPrefValue:blobValue
                              forKey:@"prefBlob"
                             andType:prefType
                            withName:prefName
              inManagedObjectContext:context];
        
}

+ (NSData *)prefBlobForType:(NSString *)prefType
                   withName:(NSString *)prefName 
               defaultValue:(NSData *)defaultValue 
     inManagedObjectContext:(NSManagedObjectContext *)context
{
    
    return [DocumentPreference prefValueForKey:@"prefBlob"
                                       andType:prefType
                                      withName:prefName
                                  defaultValue:defaultValue
                        inManagedObjectContext:context];
    
}

@end
