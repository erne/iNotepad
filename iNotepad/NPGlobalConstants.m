//
//  NPGlobalConstants.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPGlobalConstants.h"

#define NSNotFoundRange ((NSRange){.location = (NSUInteger)NSNotFound, .length = 0UL})

@implementation NPGlobalConstants

// Notes handling
NSString * const kEmptyNoteName = @"…";
NSString * const kRowIndexesDataType = @"com.apimac.inotepad.rowindexes";
NSString * const kNotesDataType = @"com.apimac.inotepad.notes";
// Categories handling
NSString * const kCategoryIdentifier = @"Category";
NSString * const kAllNotesCategoryIdentifier = @"AllNotesCategory";
NSString * const kRecentNotesCategoryIdentifier = @"RecentNotesCategory";
NSString * const kSmartCategoryIdentifier = @"SmartCategory";
// Toolbar
NSString * const kHistoryToolIdentifier = @"com.apimac.inotepad.navigationtool";

// Preferences constants
NSString * const kTimesLaunched = @"MenuIDS";  // hide this info with fake name
NSString * const kShowWelcomeKey = @"ShowWelcome";
NSString * const kNumberPagesWhenPrinting = @"NumberPagesWhenPrinting";
NSString * const kTopBottomPrintMargins = @"TopBottomPrintMargins";
NSString * const kLeftRightPrintMargins = @"LeftRightPrintMargins";
NSString * const kRulerUnitsKey = @"RulerUnits";
NSString * const kRulerUnitsChangeNotification = @"RulerUnitsChanged";
NSString * const kDefaultFontKey = @"DefaultFont";
NSString * const kDefaultFontChangeNotification = @"DefaultFontChanged";
NSString * const kSelectedPaneKey = @"SelectedPane";
NSString * const kExportFileTypeKey = @"ExportFileType";
NSString * const kExportFileEncodingKey = @"ExportFileEncoding";
NSString * const kExportAddExtensionKey = @"ExportAddExtension";

+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error
{
    
    if (!regexString) {
        return NO;
    }
    
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regexString
                                                                           options:0
                                                                             error:error];
    
    if (!regex) {
        return NO;
    }

    return YES;
    
}

+ (BOOL)indexValid:(NSInteger)index inArray:(NSArray *)array
{
	
	if (array) {
		return (index >= 0) && (index < [array count]);
	}
	
	return NO;
	
}

+ (BOOL)fileIsInvisibleAtPath:(NSString *)itemPath
{
	
	assert(itemPath);
	
    NSURL *fileURL = [NSURL fileURLWithPath:itemPath];
    
    if (fileURL) {
//        NSError *error;
        NSNumber *value;
        if ([fileURL getResourceValue:&value
                               forKey:NSURLIsHiddenKey
                                error:NULL]) {
            return [value boolValue];
        }
    }
    
    return NO;
    
//	FSRef fsRef;
//	const UInt8 *path = (UInt8 *)[itemPath UTF8String];
//	OSStatus stat = FSPathMakeRef(path, &fsRef, NULL);
//	if (stat) {
//		fprintf(stderr, "FSPathMakeRef error for %s\n", path);
//		// can't get info, so assume it is visible
//		return NO;
//	}
//	
//	FSCatalogInfo catInfo;
//	HFSUniStr255 name;
//	OSErr err = FSGetCatalogInfo(&fsRef, kFSCatInfoFinderInfo, &catInfo, &name, NULL, NULL);
//	if (err) {
//		fprintf(stderr, "FSGetCatalogInfo error for %s\n", path);
//		// can't get info, so assume it is visible
//		return NO;
//	}
//	
//	// test for a dot file
//	if (name.unicode[0] == '.') {
//		// is dot invisible
//		return YES;
//	}
//	
//	FInfo *finderInfo = (FInfo *)&(catInfo.finderInfo);
//	Boolean isInvisible = ((finderInfo->fdFlags)&kIsInvisible)!=0;
//	if (isInvisible) {
//		// is hfs invisible
//		return YES;
//	}
//	
//	return NO;
}

@end
