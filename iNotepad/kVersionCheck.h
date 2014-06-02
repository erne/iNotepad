//
//  kVersionCheck.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol kVersionCheckDelegate <NSObject>

- (void)versionCheckCompleteNotification:(NSNotification *)aNotification;

@end

@interface kVersionCheck : NSObject

extern NSString * const kVersionCheckNotification;
extern NSString * const kVersionCheckLastVersionKey;
extern NSString * const kVersionCheckDownloadURLKey;
extern NSString * const kVersionCheckTitleTextKey;
extern NSString * const kVersionCheckInfoTextKey;
extern NSString * const kVersionCheckErrorKey;

+ (kVersionCheck *)sharedInstance;

- (void)checkVersion;

@property (weak) IBOutlet id<kVersionCheckDelegate> delegate;

@property (readonly) NSDictionary *versionDictionary;

@end
