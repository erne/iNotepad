//
//  kVersionCheck.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "kVersionCheck.h"

@interface kVersionCheck ()

- (BOOL)parseData:(NSData *)data error:(NSError *__autoreleasing *)error;
- (BOOL)parseString:(NSString *)versionsString error:(NSError *__autoreleasing *)error;
- (void)updateAvailable;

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
    
    NSURL *versionsURL = [NSURL URLWithString:@"http://www.apimac.com/version_checking/versions.txt"];
    
    NSError __autoreleasing *error;
    
    NSString *versionsString = [NSString stringWithContentsOfURL:versionsURL
                                                        encoding:NSUTF8StringEncoding
                                                           error:&error];
    
    if (!versionsString) {
        
        self.versionDictionary = @{kVersionCheckErrorKey: error};
        NSLog(@"Error retrieving versions data: %@", error.localizedDescription);
        
    } else {
        
        error = nil;
        
        if ([self parseString:versionsString error:&error]) {
            
            [[NSUserDefaults standardUserDefaults] setObject:[NSDate date] forKey:kLastUpdatesCheck];
            
            NSString *appVersionString = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
            NSInteger appVersionNumber = [[appVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
            
            NSString *lastAppVersionString = self.versionDictionary[@"lastVersion"];
            NSInteger lastAppVersionNumber = [[lastAppVersionString stringByReplacingOccurrencesOfString:@"." withString:@""] integerValue];
            
            if (appVersionNumber < lastAppVersionNumber) {
                
                [self updateAvailable];
                
            } else {
                
                // pass a meaningful error to dictionary
                NSString *tag = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
                NSString *localizedDescription = [NSString stringWithFormat:NSLocalizedStringFromTable(@"No updates available for %@.", @"Registration", @"No updates available"), tag];
                NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Application is up to date.", @"Registration", @"Application is up to date"), tag];
                NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                                  NSLocalizedFailureReasonErrorKey: localizedFailureReason};
                error = [NSError errorWithDomain:NSOSStatusErrorDomain code:666 userInfo:errorDictionary];
                
                self.versionDictionary = @{kVersionCheckErrorKey: error};
                
            }
            
        } else {
            
            self.versionDictionary = @{kVersionCheckErrorKey: error};
            
        }
        
    }
    
    NSNotification *aNotification = [NSNotification notificationWithName:kVersionCheckNotification object:self userInfo:self.versionDictionary];
    [[NSNotificationCenter defaultCenter] postNotification:aNotification];
    [self.delegate versionCheckCompleteNotification:aNotification];
    
}

- (BOOL)parseData:(NSData *)data error:(NSError *__autoreleasing *)error
{
    
    NSString *versionsString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
//    NSLog(@"%@", versionsString);
    
    return [self parseString:versionsString error:error];
    
}

- (BOOL)parseString:(NSString *)versionsString error:(NSError *__autoreleasing *)error
{
    
//    NSLog(@"%@", versionsString);
    
//    NSError __autoreleasing *error;
    
    NSString *tag = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
    // temporary test // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    tag = @"notepad";
    NSString *pattern = [NSString stringWithFormat:@"^<%@>(.*)^</%@>", tag, tag];
    
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                                           options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
                                                                             error:error];
    
    if (*error) {
        return NO;
    }
    
    NSTextCheckingResult *match = [regex firstMatchInString:versionsString
                                                    options:0
                                                      range:NSMakeRange(0, versionsString.length)];
    
    if (!match) {
        if (error != NULL) {
            // pass a meaningful error to caller
            NSString *localizedDescription = NSLocalizedStringFromTable(@"Cannot parse update data.", @"Registration", @"Cannot parse update data");
            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Update data for %@ not found.", @"Registration", @"Update data for app not found"), tag];
            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:666 userInfo:errorDictionary];
        }
        return NO;
    }
    
    NSString *appVersionString = [versionsString substringWithRange:[match rangeAtIndex:1]];
    
//    NSLog(@"%@", appVersionString);
    
    tag = [[NSBundle mainBundle] preferredLocalizations][0];
    tag = [[NSLocale localeWithLocaleIdentifier:@"en"] displayNameForKey:NSLocaleIdentifier value:tag];
//    tag = [[NSLocale currentLocale] displayNameForKey:NSLocaleIdentifier value:tag];
    pattern = [NSString stringWithFormat:@"^<%@>(.*)^</%@>", tag, tag];
    
    regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                      options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
                                                        error:error];
    
    if (*error) {
        return NO;
    }
    
    match = [regex firstMatchInString:appVersionString
                              options:0
                                range:NSMakeRange(0, appVersionString.length)];
    
    if (!match) {
        if (error != NULL) {
            // pass a meaningful error to caller
            NSString *localizedDescription = NSLocalizedStringFromTable(@"Cannot parse update data.", @"Registration", @"Cannot parse update data");
            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Localized data for %@ not found.", @"Registration", @"Localized data for locale not found"), tag];
            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:666 userInfo:errorDictionary];
        }
        return NO;
    }
    
    appVersionString = [appVersionString substringWithRange:[match rangeAtIndex:1]];
    
//    NSLog(@"%@", appVersionString);
    
    NSRange range = NSMakeRange(0, appVersionString.length);
    
    NSArray *versionKeys = @[kVersionCheckLastVersionKey, kVersionCheckDownloadURLKey, kVersionCheckTitleTextKey, kVersionCheckInfoTextKey];
    //@"^<lastversion>(.*)</lastversion>|^<downloadurl>(.*)</downloadurl>|^<titletext>(.*)</titletext>|^<infotext>(.*)</infotext>"
    pattern = [NSString stringWithFormat:@"^<%@>(.*)</%@>|^<%@>(.*)</%@>|^<%@>(.*)</%@>|^<%@>(.*)</%@>",
               versionKeys[0], versionKeys[0],
               versionKeys[1], versionKeys[1],
               versionKeys[2], versionKeys[2],
               versionKeys[3], versionKeys[3]];
    
    regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                      options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators | NSRegularExpressionAnchorsMatchLines
                                                        error:error];
    
    if (*error) {
        return NO;
    }
    
    __block NSMutableDictionary *versionDictionary = [NSMutableDictionary dictionaryWithCapacity:4];
    
    [regex enumerateMatchesInString:appVersionString
                            options:0
                              range:range
                         usingBlock:^(NSTextCheckingResult *result, NSMatchingFlags flags, BOOL *stop) {
                             for (NSInteger i = 1; i < [result numberOfRanges]; i++) {
                                 if (!NSEqualRanges([result rangeAtIndex:i], NSNotFoundRange)) {
                                     versionDictionary[versionKeys[i - 1]] = [appVersionString substringWithRange:[result rangeAtIndex:i]];
//                                     NSLog(@"%@", [appVersionString substringWithRange:[result rangeAtIndex:i]]);
                                     break;
                                 }
                             }
                         }];
    
    if (versionDictionary.count == 0) {
        if (error != NULL) {
            // pass a meaningful error to caller
            NSString *localizedDescription = NSLocalizedStringFromTable(@"Cannot parse update data.", @"Registration", @"Cannot parse update data");
            NSString *localizedFailureReason = [NSString stringWithFormat:NSLocalizedStringFromTable(@"No data found.", @"Registration", @"No data found"), tag];
            NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: localizedDescription,
                                              NSLocalizedFailureReasonErrorKey: localizedFailureReason};
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:666 userInfo:errorDictionary];
        }
        return NO;
    }
    
    self.versionDictionary = [NSDictionary dictionaryWithDictionary:versionDictionary];
    
    return YES;
    
}

- (void)updateAvailable
{
    
    // leave it to subclasses
    
}

@end
