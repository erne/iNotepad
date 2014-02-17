//
//  NPGlobalConstants.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

#define NSNotFoundRange ((NSRange){.location = (NSUInteger)NSNotFound, .length = 0UL})
typedef void (^AnimationCompletionBlock)();

@interface NPGlobalConstants : NSObject

// Search properties
typedef NS_ENUM(NSUInteger, searchStyle) {
	// options used by scope bar (wrap around option actually always active, removed from scope bar user selectable options)
	searchStyleFoundNotes = 1,  // limit search only to currently selected notes
	searchStyleWrapAround = 2   // wrap around found notes when navigating results
};

typedef NS_ENUM(NSUInteger, searchMode) {
	// options used by search field
	searchModeEasy = 1,  // easy search
	searchModeRegex = 2   // regex search
};

typedef NS_ENUM(NSUInteger, searchScope) {
	// options used by scope bar
    searchScopeCurrent = 0,  // limit search only to the notes in the current category
    searchScopeAll = 1   // search in all notes
};

// Notes handling
extern NSString * const kEmptyNoteName;
extern NSString * const kRowIndexesDataType;
extern NSString * const kNotesDataType;
// Categories handling
extern NSString * const kCategoryIdentifier;
extern NSString * const kAllNotesCategoryIdentifier;
extern NSString * const kNoCategoryIdentifier;
extern NSString * const kRecentNotesCategoryIdentifier;
extern NSString * const kSmartCategoryIdentifier;
// Toolbar
extern NSString * const kHistoryToolIdentifier;
extern NSString * const kLockToolIdentifier;
extern NSString * const kDefaultStyleToolIdentifier;
extern NSString * const kTextSizeToolIdentifier;
extern NSString * const kSpellCheckToolIdentifier;
// Preferences constants
extern NSString * const kTimesLaunched;
extern NSString * const kShowWelcomeKey;
extern NSString * const kNumberPagesWhenPrinting;
extern NSString * const kTopBottomPrintMargins;
extern NSString * const kLeftRightPrintMargins;
extern NSString * const kRulerUnitsKey;
extern NSString * const kRulerUnitsChangeNotification;
extern NSString * const kDefaultFontKey;
extern NSString * const kDefaultFontColorKey;
extern NSString * const kDefaultFontChangeNotification;
extern NSString * const kSelectedPaneKey;
extern NSString * const kExportFileTypeKey;
extern NSString * const kExportFileEncodingKey;
extern NSString * const kExportAddExtensionKey;

+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error ;
+ (BOOL)indexValid:(NSInteger)index inArray:(NSArray *)array;
+ (BOOL)fileIsInvisibleAtPath:(NSString *)itemPath;
+ (NSString *)realHomeDirectory;
+ (NSString *)stringByAbbreviatingWithTildeInPath:(NSString *)itemPath;
+ (NSManagedObject *)getManagedObject:(NSManagedObject *)object inContext:(NSManagedObjectContext *)context;
+ (NSArray *)getManagedObjects:(NSArray *)objects inContext:(NSManagedObjectContext *)context;
+ (void)showMessagePopover:(NSString *)message fromView:(NSView *)view inFrame:(NSRect)frame;

@end

@interface NPTagMessenger : NSObject

@property (readwrite, nonatomic) NSInteger tag;

@end
