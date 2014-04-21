//
//  NPDocumentPreference.h
//  Notepad
//
//  Created by Ernesto Giannotta on 10-05-12.
//  Copyright (c) 2012 Arti Sonanti. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


/*!
 @class NPDocumentPreference
 
 NPDocumentPreference is a subclass of the managed object class that holds data needed to manage persistence on a document basis
 */
@interface NPDocumentPreference : NSManagedObject

@property (nonatomic, retain) NSData * prefBlob;
@property (nonatomic, retain) NSNumber * prefBoolean;
@property (nonatomic, retain) NSNumber * prefInteger;
@property (nonatomic, retain) NSString * prefName;
@property (nonatomic, retain) NSData * prefPict;
@property (nonatomic, retain) NSString * prefString;
@property (nonatomic, retain) NSString * prefType;

@end
