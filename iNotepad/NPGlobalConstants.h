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
typedef void (^AnimationCompletionBlock)(void);

/*!
 A place to store globally useful constants and methods.
 */
@interface NPGlobalConstants : NSObject

#ifdef REG_REQUIRED

// registration

#define	MAX_NOTES_LIMIT	10	// max notes allowed for unregistered app
#define	MAX_CATEGORIES_LIMIT	10	// max tags allowed for unregistered app
#define	MAX_FILES_LIMIT	2	// max notepad files allowed for unregistered app

/*!
 * Enum type defining unregistred features.
 *
 * addNoteFeature = 1
 *
 * addFileFeature = 2
 */
typedef NS_ENUM(NSUInteger, unregisteredFeature) {
    // options used by registration warnings
    addNoteFeature = 1,  // limit note creation
    addFileFeature = 2,   // limit file creation
    addCategoryFeature = 3   // limit category creation
};

#endif  // REG_REQUIRED

// Search properties
/*!
 * @enum searchStyle
 * Enum type defining search styles.
 *
 * searchStyleFoundNotes = 1 - limit search only to currently selected notes.
 *
 * searchStyleWrapAround = 2 - wrap around found notes when navigating results.
 */
typedef NS_ENUM(NSUInteger, searchStyle) {
	// options used by scope bar (wrap around option actually always active, removed from scope bar user selectable options)
	searchStyleFoundNotes = 1,  // limit search only to currently selected notes
	searchStyleWrapAround = 2   // wrap around found notes when navigating results
};

/*!
 * Enum type defining search modes.
 *
 * searchModeEasy = 1 - easy search.
 *
 * searchModeRegex = 2 - regex search.
 */
typedef NS_ENUM(NSUInteger, searchMode) {
	// options used by search field
	searchModeEasy = 1,  // easy search
	searchModeRegex = 2   // regex search
};

/*!
 * Enum type defining search scope.
 *
 * searchScopeCurrent = 0 - limit search only to the notes in the current category.
 *
 * searchScopeAll = 1 - search in all notes.
 */
typedef NS_ENUM(NSUInteger, searchScope) {
	// options used by scope bar
    searchScopeCurrent = 0,  // limit search only to the notes in the current category
    searchScopeAll = 1   // search in all notes
};

// links
/*!
 * Enum type defining URL tags.
 *
 * helpURL = 0 - triggers the Help URL.
 *
 * siteURL = 1 - triggers the Apimac site URL.
 *
 * storeURL = 2 - triggers the Apimac store URL.
 *
 * downloadURL = 3 - triggers the Apimac download page URL.
 */
typedef NS_ENUM(NSUInteger, URLTag) {
    // options used by open URL
    helpURL = 0,  // triggers the Help URL
    siteURL = 1,   // triggers the Apimac site URL
    storeURL = 2, // triggers the Apimac store URL
    downloadURL = 3 // triggers the Apimac download page URL
};

/*!
 Web address of Apimac.
 */
extern NSString * const kApimacSiteUrl;
/*!
 Web address of Apimac Support page.
 */
extern NSString * const kHelpUrl;
/*!
 Web address of Apimac Store.
 */
extern NSString * const kSecureOrderFormUrl;
/*!
 Web address of Apimac Store.
 */
extern NSString * const kDownloadPageUrl;

// Notes handling
/*!
 Default title for an empty note with no name.
 */
extern NSString * const kEmptyNoteName;
/*!
 Identifier for the internal Row Indexes data type, useful for drag and drop.
 */
extern NSString * const kRowIndexesDataType;
/*!
 Identifier for the internal Notes data type, useful for drag and drop.
 */
extern NSString * const kNotesDataType;

// Categories handling
/*!
 Identifier for a plain Category object.
 */
extern NSString * const kCategoryIdentifier;
/*!
 Identifier for a fetched Category object representing a fetch for all Notes.
 */
extern NSString * const kAllNotesCategoryIdentifier;
/*!
 Identifier for a fetched Category object representing a fetch for Notes not linked to any custom defined Category.
 */
extern NSString * const kNoCategoryIdentifier;
/*!
 Identifier for a fetched Category object representing a fetch for Notes recently modified.
 */
extern NSString * const kRecentNotesCategoryIdentifier;
/*!
 Identifier for a fetched Category object representing a fetch for Notes matching an user defined predicate.
 */
extern NSString * const kSmartCategoryIdentifier;
/*!
 Identifier for a Category object installed by default.
 */
extern NSString * const kDefaultCategoryIdentifier;

// Toolbar
/*!
 Identifier for the toolbar item used to create a separator for the notes list.
 */
extern NSString * const kNotesSeparatorIdentifier;
/*!
 Identifier for the toolbar item used to toggle the sidebar.
 */
extern NSString * const kSidebarToolIdentifier;
/*!
 Identifier for the toolbar item used to create a new note.
 */
extern NSString * const kNewNoteToolIdentifier;
/*!
 Identifier for the toolbar item used to create a new note.
 */
extern NSString * const kDeleteToolIdentifier;
/*!
 Identifier for the toolbar item handling history navigation.
 */
extern NSString * const kHistoryToolIdentifier;
/*!
 Identifier for the toolbar item handling the note info.
 */
extern NSString * const kInfoToolIdentifier;
/*!
 Identifier for the toolbar item handling the password setting.
 */
extern NSString * const kLockToolIdentifier;
/*!
 Identifier for the toolbar item used to apply of the default text style to the selected portion of Note text.
 */
extern NSString * const kDefaultStyleToolIdentifier;
/*!
 Identifier for the toolbar item used to resize the selected portion of Note text.
 */
extern NSString * const kTextSizeToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the spell checker panel.
 */
extern NSString * const kSpellCheckToolIdentifier;
/*!
 Identifier for the toolbar item used to handle printing.
 */
extern NSString * const kPrintToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the share panel.
 */
extern NSString * const kShareToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the ruler bar.
 */
extern NSString * const kRulerToolIdentifier;
/*!
 Identifier for the toolbar item used to open the fonts panel.
 */
extern NSString * const kFontsToolIdentifier;
/*!
 Identifier for the toolbar item used to open the colors pane.
 */
extern NSString * const kColorsToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the share panel.
 */
extern NSString * const kShowInListToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the tags bar.
 */
extern NSString * const kTagsToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the image edit panel.
 */
extern NSString * const kImageToolIdentifier;
/*!
 Identifier for the toolbar item used to handle the zoom.
 */
extern NSString * const kZoomToolIdentifier;

/*!
 The key for the user defaults entry of toolbar configuration, must precede the toolbar identifier
 */
extern NSString * const kToolbarConfigurationKey;
/*!
 The key for the user defaults entry of the default item identifiers in the toolbar configuration dictionary
 */
extern NSString * const kToolbarDefaultItemIdentifiersKey;
/*!
 The key for the user defaults entry of the item identifiers in the toolbar configuration dictionary
 */
extern NSString * const kToolbarItemIdentifiersKey;

/*!
 A key for the toolbar insertion options dictionary, the expected value for this key is an NSNumber indicating a preferred index for the insertion.
 */
extern NSString * const kToolbarInsertionPreferredLocationKey;
/*!
 A key for the toolbar insertion options dictionary, the expected value for this key is an NSString indicating a toolbar item identifier preferred to be adjacent to the insertion index.
 */
extern NSString * const kToolbarInsertionPreferredAdjacentIdentifierKey;
/*!
 A key for the toolbar insertion options dictionary, the expected value for this key is an NSNumber holding a bool indicating a preference to have the insertion index before the preferred adjacent item.
 This will be used only if we have a value in preferred adjacent item entry.
 */
extern NSString * const kToolbarInsertionPreferBeforeKey;

// Notes List handling
/*!
 Identifier for the tableview column that displays the Note title.
 */
extern NSString * const kNoteTitleColumnIdentifier;
/*!
 Identifier for the tableview column that displays the creation date of the Note.
 */
extern NSString * const kNoteCreatedColumnIdentifier;
/*!
 Identifier for the tableview column that displays the modification date of the Note.
 */
extern NSString * const kNoteModifiedColumnIdentifier;

// Preferences constants
/*!
 Key for the preferences general pane identifier.
 */
extern NSString * const kGeneralPane;
/*!
 Key for the preferences updates pane identifier.
 */
extern NSString * const kUpdatesPane;
/*!
 Key for the preferences registration pane identifier.
 */
extern NSString * const kRegistrationPane;
/*!
 Key for the preferences in app purchase pane identifier.
 */
extern NSString * const kAppStorePane;
/*!
 Key for the preferences number value recording how many times the application has been run.
 */
extern NSString * const kTimesLaunched;
/*!
 Key for the preferences number value recording how many times the application has been run.
 */
extern NSString * const kTimesCreated;
/*!
 Key for the preferences bool value determining whether the user wants the Welcome window to be always opened on application launch.
 */
extern NSString * const kShowWelcomeKey;
/*!
 Key for the preferences bool value determining whether the user wants the page number to be printed in the footer of the page.
 */
extern NSString * const kNumberPagesWhenPrinting;
/*!
 Key for the preferences number value determining how much margin must be left at top and bottom of a printed page.
 */
extern NSString * const kTopBottomPrintMargins;
/*!
 Key for the preferences number value determining how much margin must be left at left and right of a printed page.
 */
extern NSString * const kLeftRightPrintMargins;
/*!
 Key for the preferences string value determining which units should be used for the Note text ruler.
 */
extern NSString * const kRulerUnitsKey;
/*!
 Identifier for the notification sent when the units to be used for the Note text ruler must be changed.
 */
extern NSString * const kRulerUnitsChangeNotification;
/*!
 Key for the preferences data value determining which default font should be used for the Note text.
 */
extern NSString * const kDefaultFontKey;
/*!
 Key for the preferences data value determining which default font color should be used for the Note text.
 */
extern NSString * const kDefaultFontColorKey;
/*!
 Key for the preferences data value determining which default paragraph style should be used for the Note text.
 */
extern NSString * const kDefaultParagraphStyleKey;
/*!
 Identifier for the notification sent when the default font to be used for the Note text must be changed.
 */
extern NSString * const kDefaultFontChangeNotification;
/*!
 Key for the preferences string value holding the identifier of the last selected preferences pane.
 */
extern NSString * const kSelectedPaneKey;
/*!
 Key for the preferences string value determining which file type should be used for the Note text export.
 */
extern NSString * const kExportFileTypeKey;
/*!
 Key for the preferences integer value determining which text encoding should be used for the Note plain text export.
 */
extern NSString * const kExportFileEncodingKey;
/*!
 Key for the preferences bool value determining if the user wants an extension to be added by default for the Note plain text export.
 */
extern NSString * const kExportAddExtensionKey;
/*!
 Key for the preferences bool value determining if the user wants alternate rows in the notes list.
 */
extern NSString * const kAlternateRowsInNotesListKey;

// zoom constants
/*!
 Identifier for the notification sent when the note zoom changes.
 */
extern NSString * const kMagnifyTextViewNotification;
// keys for the zoom notification object
extern NSString * const kTextViewKey;
extern NSString * const kZoomFactorKey;


#ifndef XSTORE

/*!
 Key for the registration dictionary string value holding the user name.
 */
extern NSString * const kUserName;
/*!
 Key for the registration dictionary string value holding the registration code.
 */
extern NSString * const kPref;

/*!
 Key for the preferences bool value determining if the user wants to skip the update for a version.
 */
extern NSString * const kSkipUpdateVersion;
/*!
 Key for the preferences bool value determining if the user wants to enable the automatic version check feature.
 */
extern NSString * const kAutoCheckForUpdates;
/*!
 Key for the preferences date value storing when check for updates was last performed.
 */
extern NSString * const kLastUpdatesCheck;

#elif defined XSTORE_LITE

/*!
The in app purchase identifier.
 */
extern NSString * const iNotepadActivation;
/*!
 Identifier for the notification sent when the app store status changed.
 */
extern NSString * const kAppStoreStatusChangeNotification;

#endif // !XSTORE

+ (BOOL)isCool;

/*!
 Class method to check whether the passed regex syntax is valid.
 @param regexString
 The regex string to evaluate.
 @param error
 An error object passed by reference to be filled with error info when check fails.
 @result
 YES if the regex syntax is valid, NO otherwise.
 */
+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error ;

/*!
 Class method to try to build a valid regex syntax based on the passed string.
 @param regexString
 The regex string to evaluate.
  @result
 A valid regex string.
 */
+ (NSString *)guessRegex:(NSString *)regexString;

/*!
 Class method to check whether the passed index is within the bounds of the passed array.
 @param index
 The index to evaluate.
 @param array
 The array whose bounds are to be checked.
 @result
 YES if the index is within the bounds of the passed array, NO otherwise.
 */
+ (BOOL)indexValid:(NSInteger)index inRange:(NSRange)range;

/*!
 Class method to check whether the passed path refers to an item that is not visible in the Finder.
 @param itemPath
 The path to the file to be checked.
 @result
 YES if the file is invisible, NO otherwise.
 */
+ (BOOL)fileIsInvisibleAtPath:(NSString *)itemPath;

/*!
 Class method to get the actual Home directory of the current user and not the one within the sandboxed fence.
 */
+ (NSString *)realHomeDirectory;

/*!
 Class method to get the real home abbreviated version of a file path in a sandboxed app.
 */
+ (NSString *)stringByAbbreviatingWithTildeInPath:(NSString *)itemPath;

/*!
 Class method to get the instance of the passed managed object within the passed context.
 @param object
 The managed object whose instance we want to be referred to the passed context.
 @param context
 The managed object context to which the returned instance of the object will refer.
 @result
 The object instance referring to the passed context or nil if it can't be retrieved.
 */
+ (NSManagedObject *)getManagedObject:(NSManagedObject *)object inContext:(NSManagedObjectContext *)context;

/*!
 Class method to get an array of managed object instances from passed array within the passed context.
 @param objects
 The array containing the managed object whose instance we want to be referred to the passed context.
 @param context
 The managed object context to which the returned instance of the object will refer.
 @result
 The array containing the object instances referring to the passed context which can be empty if none can't be retrieved.
 */
+ (NSArray *)getManagedObjects:(NSArray *)objects inContext:(NSManagedObjectContext *)context;

/*!
 Class method to spawn a popover with a message.
 @param message
 The message string that the popover will display.
 @param view
 The view that will spawn the popover.
 @param frame
 The rect in the view where the popover will pop out.
 */
+ (void)showMessagePopover:(NSString *)message fromView:(NSView *)view inFrame:(NSRect)frame;

/*!
 Class method to close the popover with a message.
*/
+ (void)closeMessagePopover;

/*!
 Class method to composite the passed image with a down arrow at bottom right, used to represent a pull down menu.
 */
+ (NSImage *)pulldownArrowWithImage:(NSImage *)image;

/*!
 Class utility method to get a float normalized to nearest passed quantum step.
 */
+ (CGFloat)normalizedFactor:(CGFloat)factor quantum:(CGFloat)quantum;

@end

/*!
 A class that defines a simple object with the tag property.
 */
@interface NPTagMessenger : NSObject

- (id)initWithTag:(NSInteger)tag;

@property (readwrite, nonatomic) NSInteger tag;

@end

/*!
 A class that defines a simple object with the represented object property.
 */
@interface NPObjectMessenger : NSObject

- (id)initWithObject:(id)object;

@property (strong, readwrite, nonatomic) id representedObject;

@end

