//
//  kVersionCheck.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "kVersionCheck.h"

@implementation kVersionCheckError

NSString * const kVersionCheckErrorDomain = @"kVersionCheckErrorDomain";

- (NSString *)localizedDescription
{
    
    if (![self.domain isEqualToString:kVersionCheckErrorDomain]) {
        // we want this description for our error if it was not generated in our domain
        return NSLocalizedStringFromTable(@"Version check failed.", @"Registration", @"Version check failed");
        
    }
    
    return [super localizedDescription];
    
}

- (NSString *)localizedFailureReason
{
    
    NSString *reason = [super localizedFailureReason];
    
    if (!reason) {
        
        NSError *underlyingError = self.userInfo[NSUnderlyingErrorKey];
        if (underlyingError) {
            reason = [underlyingError localizedFailureReason];
        }
        
    }
    
    if (!reason) {
        // fallback
        reason = NSLocalizedString(@"Try again later.", @"Try again later.");
    }
    
    return reason;
    
}

- (NSString *)localizedRecoverySuggestion
{
    
    NSString *suggestion = [super localizedRecoverySuggestion];
    
    if (!suggestion) {
        
        // get the name of the app
        NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
        
        suggestion = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Please check if there is an update for %@ in the download page of our website.", @"Registration", @"Please check download page"),appName];

    }
    
    return suggestion;
    
}

- (NSArray *)localizedRecoveryOptions
{
    
    NSArray *options = [super localizedRecoveryOptions];
    
    if (!options && self.code != kVersionCheckErrorNoUpdates) {
        
        options = @[NSLocalizedStringFromTable(@"Go to Download Page", @"Registration", @"Go to Download Page"),
                    NSLocalizedString(@"Cancel", @"Cancel")];
        
    }
    
    return options;
    
}

@end

@interface kVersionCheck ()

/*!
 Private method to parse a data object containing the versions string.
 */
- (BOOL)parseData:(NSData *)data error:(NSError *__autoreleasing *)error;
/*!
 Private method to parse the versions string.
 @param error
 An error object to be filled with error data if the parsing fails.
 @result
 YES if the parsing succeeded, NO otherwise.
 */
- (BOOL)parseString:(NSString *)versionsString error:(NSError *__autoreleasing *)error;
/*!
 Private method to get data for a specified locale.
 */
- (NSString *)localizedData:(NSString *)data forLocaleName:(NSString *)localeName error:(NSError *__autoreleasing *)error;
/*!
 Private method to be let subclasses handle the retrieving of an update, the default implementation does nothing.
 */
- (void)updateAvailable;

// private writable redeclaration of the versionDictionary property
@property (strong, nonatomic, readwrite) NSDictionary *versionDictionary;

@end

@implementation kVersionCheck

NSString * const kVersionCheckNotification = @"kVersionCheckNotification";
NSString * const kVersionCheckLastVersionKey = @"lastVersion";
NSString * const kVersionCheckDownloadURLKey = @"downloadURL";
NSString * const kVersionCheckTitleTextKey = @"titleText";
NSString * const kVersionCheckInfoTextKey = @"infoText";
NSString * const kVersionCheckErrorKey = @"error";

+ (instancetype)sharedInstance
{
	
    // single instance
    static kVersionCheck *sharedInstance = nil;
    
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    
	return sharedInstance;
    
}

- (void)checkVersion
{
    
//    NSError *__autoreleasing error;
    
    // the URL where versions file resides
    NSString *versionURLString = @"https://www.apimac.com/version_checking/iNotepad.xml"; // @"http://www.apimac.com/version_checking/versions.txt"
    NSURL *versionsURL = [NSURL URLWithString:versionURLString];
//    NSURLRequest *request = [NSURLRequest requestWithURL:versionsURL
//                                             cachePolicy:NSURLRequestReloadIgnoringCacheData
//                                         timeoutInterval:5];
//    NSURLResponse *__autoreleasing response = nil;
//    NSData *versionData = [NSURLConnection sendSynchronousRequest:request
//                                                returningResponse:&response
//                                                            error:&error];
    
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:versionsURL completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        
        if (error) {
            // no versions string, stuff the error into the dictionary
            NSLog(@"Error retrieving versions data: %@", error.localizedDescription);
            // an instance of our custom error class
            self.versionDictionary = @{kVersionCheckErrorKey: [kVersionCheckError errorWithDomain:error.domain
                                                                                             code:error.code
                                                                                         userInfo:error.userInfo] };
        } else {
            
            //    // attempt to get the contents of the versions file into a string
            //    NSString *versionsString = [NSString stringWithContentsOfURL:versionsURL
            //                                                        encoding:NSUTF8StringEncoding
            //                                                           error:&error];
            
            // attempt to get the contents of the versions file into a string
            NSString *versionsString = [[NSString alloc] initWithData:data
                                                             encoding:NSUTF8StringEncoding];
            
            if (!versionsString) {
                // no versions string, stuff the error into the dictionary
                NSLog(@"Error retrieving versions data: %@", error.localizedDescription);
                //        NSString *localizedDescription = NSLocalizedStringFromTable(@"Error retrieving versions data.", @"Registration", @"Error retrieving versions data");
                NSString *localizedDescription = NSLocalizedStringFromTable(@"Version check failed.", @"Registration", @"Version check failed");
                NSString *localizedFailureReason = NSLocalizedStringFromTable(@"Versions data is invalid.", @"Registration", @"Versions data is invalid");
                NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                                  NSLocalizedFailureReasonErrorKey: localizedFailureReason};
                error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
                                                       code:kVersionCheckErrorNoData
                                                   userInfo:errorDictionary];
                
                self.versionDictionary = @{kVersionCheckErrorKey: error};
                
            } else {
                
                // reset the error (just in case)
                error = nil;
                
                if ([self parseString:versionsString error:&error]) {
                    // parsing succeeded
                    
                    // set the current date as the last update check date into the user defaults
                    [[NSUserDefaults standardUserDefaults] setObject:[NSDate date] forKey:kLastUpdatesCheck];
                    
                    // get the current app version
                    NSString *appVersionString = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
                    //            // convert it into a number
                    //            NSInteger appVersionNumber = [[appVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
                    
                    /* temporary test !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
                     appVersionNumber = 700;
                     appVersionString = @"10.9.10";
                     */
                    
                    
                    // get the latest app version found in the versions file
                    NSString *lastAppVersionString = self.versionDictionary[kVersionCheckLastVersionKey];
                    //            // convert it into a number
                    //            NSInteger lastAppVersionNumber = [[lastAppVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
                    
                    /* temporary test !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
                     lastAppVersionString = @"1.10.0";
                     */
                    
                    if ([lastAppVersionString compare:appVersionString
                                              options:NSNumericSearch] == NSOrderedDescending) {
                        // our app has got an update, tell it to the world
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self updateAvailable];
                        });
                        
                    } else {
                        // our app is up to date
                        // pass a meaningful error to the dictionary
                        NSString *tag = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
                        tag = [NSString stringWithFormat:@"%@ %@", tag, appVersionString];
                        NSString *localizedDescription = NSLocalizedStringFromTable(@"You're up-to-date.", @"Registration", @"You're up-to-date");
                        NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Application is up to date.", @"Registration", @"Application is up to date"), tag];
                        NSString *localizedRecoverySuggestion = [NSString stringWithFormat:NSLocalizedStringFromTable(@"%@ is currently the newest version available.", @"Registration", @"This is currently the newest version available"), tag];
                        //                NSString *localizedDescription = [NSString stringWithFormat:NSLocalizedStringFromTable(@"No updates available for %@.", @"Registration", @"No updates available"), tag];
                        NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                                          NSLocalizedFailureReasonErrorKey: localizedFailureReason,
                                                          NSLocalizedRecoverySuggestionErrorKey: localizedRecoverySuggestion};
                        error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
                                                               code:kVersionCheckErrorNoUpdates
                                                           userInfo:errorDictionary];
                        
                        self.versionDictionary = @{kVersionCheckErrorKey: error};
                        
                    }
                    
                } else {
                    // parsing failed, pass the error to the dictionary
                    self.versionDictionary = @{kVersionCheckErrorKey: error};
                    
                }
                
            }
            
        }
        
        // notify that a version check has been perfomed
        NSNotification *aNotification = [NSNotification notificationWithName:kVersionCheckNotification
                                                                      object:self
                                                                    userInfo:self.versionDictionary];
        [[NSNotificationCenter defaultCenter] postNotification:aNotification];
        [self.delegate versionCheckCompleteNotification:aNotification];

    }];
    
    [task resume];
    
//    if (error) {
//        // no versions string, stuff the error into the dictionary
//        NSLog(@"Error retrieving versions data: %@", error.localizedDescription);
//        // an instance of our custom error class
//        self.versionDictionary = @{kVersionCheckErrorKey: [kVersionCheckError errorWithDomain:error.domain
//                                                                                         code:error.code
//                                                                                     userInfo:error.userInfo] };
//    } else {
//
//        //    // attempt to get the contents of the versions file into a string
//        //    NSString *versionsString = [NSString stringWithContentsOfURL:versionsURL
//        //                                                        encoding:NSUTF8StringEncoding
//        //                                                           error:&error];
//
//        // attempt to get the contents of the versions file into a string
//        NSString *versionsString = [[NSString alloc] initWithData:versionData
//                                                         encoding:NSUTF8StringEncoding];
//
//        if (!versionsString) {
//            // no versions string, stuff the error into the dictionary
//            NSLog(@"Error retrieving versions data: %@", error.localizedDescription);
//            //        NSString *localizedDescription = NSLocalizedStringFromTable(@"Error retrieving versions data.", @"Registration", @"Error retrieving versions data");
//            NSString *localizedDescription = NSLocalizedStringFromTable(@"Version check failed.", @"Registration", @"Version check failed");
//            NSString *localizedFailureReason = NSLocalizedStringFromTable(@"Versions data is invalid.", @"Registration", @"Versions data is invalid");
//            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
//                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
//            error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
//                                                   code:kVersionCheckErrorNoData
//                                               userInfo:errorDictionary];
//
//            self.versionDictionary = @{kVersionCheckErrorKey: error};
//
//        } else {
//
//            // reset the error (just in case)
//            error = nil;
//
//            if ([self parseString:versionsString error:&error]) {
//                // parsing succeeded
//
//                // set the current date as the last update check date into the user defaults
//                [[NSUserDefaults standardUserDefaults] setObject:[NSDate date] forKey:kLastUpdatesCheck];
//
//                // get the current app version
//                NSString *appVersionString = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
//                //            // convert it into a number
//                //            NSInteger appVersionNumber = [[appVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
//
//                /* temporary test !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
//                 appVersionNumber = 700;
//                 appVersionString = @"10.9.10";
//                 */
//
//
//                // get the latest app version found in the versions file
//                NSString *lastAppVersionString = self.versionDictionary[kVersionCheckLastVersionKey];
//                //            // convert it into a number
//                //            NSInteger lastAppVersionNumber = [[lastAppVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
//
//                /* temporary test !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
//                 lastAppVersionString = @"1.10.0";
//                 */
//
//                if ([lastAppVersionString compare:appVersionString
//                                          options:NSNumericSearch] == NSOrderedDescending) {
//                    // our app has got an update, tell it to the world
//                    [self updateAvailable];
//
//                } else {
//                    // our app is up to date
//                    // pass a meaningful error to the dictionary
//                    NSString *tag = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
//                    tag = [NSString stringWithFormat:@"%@ %@", tag, appVersionString];
//                    NSString *localizedDescription = NSLocalizedStringFromTable(@"You're up-to-date.", @"Registration", @"You're up-to-date");
//                    NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Application is up to date.", @"Registration", @"Application is up to date"), tag];
//                    NSString *localizedRecoverySuggestion = [NSString stringWithFormat:NSLocalizedStringFromTable(@"%@ is currently the newest version available.", @"Registration", @"This is currently the newest version available"), tag];
//                    //                NSString *localizedDescription = [NSString stringWithFormat:NSLocalizedStringFromTable(@"No updates available for %@.", @"Registration", @"No updates available"), tag];
//                    NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
//                                                      NSLocalizedFailureReasonErrorKey: localizedFailureReason,
//                                                      NSLocalizedRecoverySuggestionErrorKey: localizedRecoverySuggestion};
//                    error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
//                                                           code:kVersionCheckErrorNoUpdates
//                                                       userInfo:errorDictionary];
//
//                    self.versionDictionary = @{kVersionCheckErrorKey: error};
//
//                }
//
//            } else {
//                // parsing failed, pass the error to the dictionary
//                self.versionDictionary = @{kVersionCheckErrorKey: error};
//
//            }
//
//        }
//
//    }
//
//    // notify that a version check has been perfomed
//    NSNotification *aNotification = [NSNotification notificationWithName:kVersionCheckNotification
//                                                                  object:self
//                                                                userInfo:self.versionDictionary];
//    [[NSNotificationCenter defaultCenter] postNotification:aNotification];
//    [self.delegate versionCheckCompleteNotification:aNotification];
    
}

- (BOOL)parseData:(NSData *)data error:(NSError *__autoreleasing *)error
{
    
    // get string from data
    NSString *versionsString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
    // call the string parse method
    return [self parseString:versionsString error:error];
    
}

- (BOOL)parseString:(NSString *)versionsString error:(NSError *__autoreleasing *)error
{
    
    // get the name of the app
//    NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
    
    // build a default error description
    NSString *localizedDescription = NSLocalizedStringFromTable(@"Version check failed.", @"Registration", @"Version check failed");
//    NSString *localizedRecoverySuggestion = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Please check if there is an update for %@ in the download page of our website.", @"Registration", @"Please check download page"),appName];
//    NSArray *localizedRecoveryOptions = @[NSLocalizedStringFromTable(@"Go to Download Page", @"Registration", @"Go to Download Page"),
//                                          NSLocalizedString(@"Cancel", @"Cancel")];

    //
//    /* temporary test !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
//    tag = @"notepad";
//     */
//
//    // build a regex pattern to find version data pertaining to our app
//    NSString *pattern = [NSString stringWithFormat:@"^<%@>(.*)^</%@>", tag, tag];
//    
//    // build a regex
//    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
//                                                                           options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
//                                                                             error:error];
//    
//    if (*error) {
//        // the regex pattern was incorrect, bail out
//        return NO;
//    }
//    
//    // get the version data
//    NSTextCheckingResult *match = [regex firstMatchInString:versionsString
//                                                    options:0
//                                                      range:NSMakeRange(0, versionsString.length)];
//    
//    if (!match) {
//        // cannot find version data pertaining to our app
//        if (error != NULL) {
//            // pass a meaningful error to dictionary
//            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Update data for %@ not found.", @"Registration", @"Update data for app not found"), tag];
//            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
//                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
//            *error = [NSError errorWithDomain:kVersionCheckErrorDomain
//                                         code:kVersionCheckErrorNoUpdateData
//                                     userInfo:errorDictionary];
//        }
//        // bail out
//        return NO;
//    }
//    
//    // get the version data pertaining to our app into a string
//    NSString *appVersionString = [versionsString substringWithRange:[match rangeAtIndex:1]];
    
//    NSString *appVersionString = versionsString;
    
    // get the localization currently used by the app
    NSString *defaultEnglishTag = @"en";
    NSString *tag = [[NSBundle mainBundle] preferredLocalizations][0];
    tag = [[NSLocale localeWithLocaleIdentifier:defaultEnglishTag] displayNameForKey:NSLocaleIdentifier value:tag];
    
    NSString *appVersionString = [self localizedData:versionsString
                                       forLocaleName:tag
                                               error:error];

    if (!appVersionString) {
        // give it a try with default english language
        tag = [[NSLocale localeWithLocaleIdentifier:defaultEnglishTag] displayNameForKey:NSLocaleIdentifier value:defaultEnglishTag];
        appVersionString = [self localizedData:versionsString
                                 forLocaleName:tag
                                         error:error];
    }
    
    if (!appVersionString) {
        // cannot find properly localized version data pertaining to our app
        if (error != NULL) {
            // pass a meaningful error to dictionary
            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Localized data for %@ not found.", @"Registration", @"Localized data for locale not found"), tag];
            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
            *error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
                                         code:kVersionCheckErrorNoLocaleData
                                     userInfo:errorDictionary];
        }
        // bail out
        return NO;
    }

//    // build a regex pattern to find version data in the current language
//    NSString *pattern = [NSString stringWithFormat:@"^<%@>(.*)^</%@>", tag, tag];
//    
//    // build a regex
//    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
//                                                      options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
//                                                        error:error];
//    
//    if (*error) {
//        // the regex pattern was incorrect, bail out
//        return NO;
//    }
//    
//    // get the localized version data
//    NSTextCheckingResult *match = [regex firstMatchInString:appVersionString
//                              options:0
//                                range:NSMakeRange(0, appVersionString.length)];
//    
//    if (!match) {
//        // cannot find properly localized version data pertaining to our app
//        if (error != NULL) {
//            // pass a meaningful error to dictionary
//            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Localized data for %@ not found.", @"Registration", @"Localized data for locale not found"), tag];
//            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
//                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
//            *error = [NSError errorWithDomain:kVersionCheckErrorDomain
//                                         code:kVersionCheckErrorNoLocaleData
//                                     userInfo:errorDictionary];
//        }
//        // bail out
//        return NO;
//    }
//
//    // get the localized version data pertaining to our app into a string
//    appVersionString = [appVersionString substringWithRange:[match rangeAtIndex:1]];

    // create a range representing all our localized version data
    NSRange range = NSMakeRange(0, appVersionString.length);
    
    // fill an array with the version data tags
    NSArray *versionKeys = @[kVersionCheckLastVersionKey, kVersionCheckDownloadURLKey, kVersionCheckTitleTextKey, kVersionCheckInfoTextKey];
    
    // build a regex pattern to retrieve the data we're interested in
    //@"^<lastversion>(.*)</lastversion>|^<downloadurl>(.*)</downloadurl>|^<titletext>(.*)</titletext>|^<infotext>(.*)</infotext>"
    NSString *pattern = [NSString stringWithFormat:@"<%@>(.*)</%@>|<%@>(.*)</%@>|<%@>(.*)</%@>|<%@>(.*)</%@>",
               versionKeys[0], versionKeys[0],
               versionKeys[1], versionKeys[1],
               versionKeys[2], versionKeys[2],
               versionKeys[3], versionKeys[3]];
    
    // build a regex
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                      options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
                                                        error:error];
    
    if (*error) {
        // the regex pattern was incorrect, bail out
        // pass a meaningful error to dictionary
        NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Incorrect regex.", @"Registration", @"Incorrect regex"), tag];
        NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                          NSLocalizedFailureReasonErrorKey: localizedFailureReason};
        
        *error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
                                                code:kVersionCheckErrorNoData
                                            userInfo:errorDictionary];
        
        return NO;
    }
    
    // init a dictionary to be used inside the code block
    __block NSMutableDictionary *versionDictionary = [NSMutableDictionary dictionaryWithCapacity:4];
    
    // enumerate all the regex matches
    [regex enumerateMatchesInString:appVersionString
                            options:0
                              range:range
                         usingBlock:^(NSTextCheckingResult *result, NSMatchingFlags flags, BOOL *stop) {
                             // iterate the result ranges, skipping the first which holds the whole found string
                             for (NSInteger i = 1; i < [result numberOfRanges]; i++) {
                                 if (!NSEqualRanges([result rangeAtIndex:i], NSNotFoundRange)) {
                                     // the range at this index holds a valid value, store it in the results dictionary using the appropriate key
                                     versionDictionary[versionKeys[i - 1]] = [appVersionString substringWithRange:[result rangeAtIndex:i]];
                                     // bail out here since the remaining ranges don't hold valid values
                                     break;
                                 }
                             }
                         }];
    
    if (versionDictionary.count == 0) {
        // cannot find proper data
        if (error != NULL) {
            // pass a meaningful error to dictionary
            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"No data found.", @"Registration", @"No data found"), tag];
            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};

            *error = [kVersionCheckError errorWithDomain:kVersionCheckErrorDomain
                                         code:kVersionCheckErrorNoData
                                     userInfo:errorDictionary];
        }
        // bail out
        return NO;
    }

    // parsing succeeded, make sure to store the results in our version dictionary
    self.versionDictionary = [NSDictionary dictionaryWithDictionary:versionDictionary];
    
    return YES;
    
}

- (NSString *)localizedData:(NSString *)data
              forLocaleName:(NSString *)localeName
                      error:(NSError *__autoreleasing *)error;
{
    
    // build a regex pattern to find version data in the required language
    NSString *pattern = [NSString stringWithFormat:@"^<%@>(.*)^</%@>", localeName, localeName];
    
    // build a regex
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                                           options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
                                                                             error:error];
    
    if (*error) {
        // the regex pattern was incorrect, bail out
        return nil;
    }
    
    // get the localized version data
    NSTextCheckingResult *match = [regex firstMatchInString:data
                                                    options:0
                                                      range:NSMakeRange(0, data.length)];
    
    if (!match) {
        // cannot find properly localized version data pertaining to our app
        // bail out
        return nil;
    }
    
    // get the localized version data pertaining to our app into a string
    return [data substringWithRange:[match rangeAtIndex:1]];

}

- (void)updateAvailable
{
    
    // leave it to subclasses
    
}

@end
