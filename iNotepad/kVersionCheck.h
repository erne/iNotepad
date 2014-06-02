//
//  kVersionCheck.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 A protocol for the kVersionCheckDelegate object.
 */
@protocol kVersionCheckDelegate <NSObject>

/*!
 A notification sent to the delegate when a version check has been performed. The notification object is the kVersionCheck and the notification userInfo is the versionDictionary.
*/
- (void)versionCheckCompleteNotification:(NSNotification *)aNotification;

@end

/*!
 An error class for the version check.
 */
@interface kVersionCheckError : NSError

/*!
 The domain identifying a version check error.
 */
extern NSString * const kVersionCheckErrorDomain;

/*!
 * Enum type defining search modes.
 *
 * kVersionCheckErrorNoUpdates = 0 - no updates found.
 *
 * kVersionCheckErrorNoUpdateData = -1 - no update data found.
 *
 * kVersionCheckErrorNoLocaleData = -2 - no locale data found.
 *
 * kVersionCheckErrorNoData = -3 - no data found.
 */
typedef NS_ENUM(NSUInteger, kVersionCheckErrorCodes) {
	// error codes for version check
	kVersionCheckErrorNoUpdates = 0,  // no updates found
	kVersionCheckErrorNoUpdateData = -1,  // no update data found
	kVersionCheckErrorNoLocaleData = -2,   // no locale data found
	kVersionCheckErrorNoData = -3   // no data found
};

@end

/*!
 A class to handle the version check.
 */
@interface kVersionCheck : NSObject

/*!
 The name identifying a version check notification. The notification object is the kVersionCheck and the notification userInfo is the versionDictionary.
 */
extern NSString * const kVersionCheckNotification;
/*!
 The key for the last version data in the version dictionary.
 */
extern NSString * const kVersionCheckLastVersionKey;
/*!
 The key for the download URL data in the version dictionary.
 */
extern NSString * const kVersionCheckDownloadURLKey;
/*!
 The key for the title data in the version dictionary.
 */
extern NSString * const kVersionCheckTitleTextKey;
/*!
 The key for the info data in the version dictionary.
 */
extern NSString * const kVersionCheckInfoTextKey;
/*!
 The key for the error data in the version dictionary.
 */
extern NSString * const kVersionCheckErrorKey;

/*!
 Method to get the singleton instance of kVersionCheck.
 */
+ (kVersionCheck *)sharedInstance;

/*!
 Method to perform the version check.
 */
- (void)checkVersion;

/*!
 A delegate object conforming to the kVersionCheckDelegate protocol.
 */
@property (weak) IBOutlet id<kVersionCheckDelegate> delegate;

/*!
 Public read only dictionary holding the check results.
 */
@property (readonly) NSDictionary *versionDictionary;

@end
