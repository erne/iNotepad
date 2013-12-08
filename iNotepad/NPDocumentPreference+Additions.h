//
//  NPDocumentPreference+Additions.h
//  Notepad
//
//  Created by Ernesto Giannotta on 07-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import "NPDocumentPreference.h"

@interface NPDocumentPreference (Additions)

+ (void)setPrefString:(NSString *)stringValue 
              forType:(NSString *)prefType 
             withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (NSString *)prefStringForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(NSString *)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

+ (void)setPrefInteger:(NSInteger)integerValue 
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (NSInteger)prefIntegerForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(NSInteger)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

+ (void)setPrefBoolean:(BOOL)booleanValue 
               forType:(NSString *)prefType 
              withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (NSInteger)prefBooleanForType:(NSString *)prefType 
                       withName:(NSString *)prefName 
                   defaultValue:(BOOL)defaultValue 
         inManagedObjectContext:(NSManagedObjectContext *)context;

+ (void)setPrefPict:(NSImage *)pictValue
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (NSImage *)prefPictForType:(NSString *)prefType 
                    withName:(NSString *)prefName 
                defaultValue:(NSImage *)defaultValue 
      inManagedObjectContext:(NSManagedObjectContext *)context;

+ (void)setPrefBlob:(NSData *)blobValue 
            forType:(NSString *)prefType 
           withName:(NSString *)prefName 
inManagedObjectContext:(NSManagedObjectContext *)context;

+ (NSData *)prefBlobForType:(NSString *)prefType 
                   withName:(NSString *)prefName 
               defaultValue:(NSData *)defaultValue 
     inManagedObjectContext:(NSManagedObjectContext *)context;

@end
