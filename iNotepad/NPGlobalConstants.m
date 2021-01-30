//
//  NPGlobalConstants.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPGlobalConstants.h"
#import "NPMessagePopoverController.h"
#import "NPDocumentController.h"

@implementation NPGlobalConstants

// links
NSString * const kApimacSiteUrl = @"http://www.apimac.com/";
NSString * const kHelpUrl = @"http://www.apimac.com/support/";  //@"http://www.apimac.com/help/notepad/"
NSString * const kSecureOrderFormUrl = @"http://www.apimac.com/store/inotepad/";  //@"http://www.apimac.com/store/"
NSString * const kDownloadPageUrl = @"http://www.apimac.com/downloads/"; 
// Notes handling
NSString * const kEmptyNoteName = @"…";
NSString * const kRowIndexesDataType = @"com.apimac.inotepad.rowindexes";
NSString * const kNotesDataType = @"com.apimac.inotepad.notes";
// Categories handling
NSString * const kCategoryIdentifier = @"Category";
NSString * const kAllNotesCategoryIdentifier = @"AllNotesCategory";
NSString * const kNoCategoryIdentifier = @"NoCategory";
NSString * const kRecentNotesCategoryIdentifier = @"RecentNotesCategory";
NSString * const kSmartCategoryIdentifier = @"SmartCategory";
NSString * const kDefaultCategoryIdentifier = @"DefaultCategory";
// Toolbar
NSString * const kNotesSeparatorIdentifier = @"com.apimac.inotepad.notesseparator";
NSString * const kSidebarToolIdentifier = @"com.apimac.inotepad.sidebartool";
NSString * const kNewNoteToolIdentifier = @"com.apimac.inotepad.newnotetool";
NSString * const kDeleteToolIdentifier = @"com.apimac.inotepad.deletetool";
NSString * const kHistoryToolIdentifier = @"com.apimac.inotepad.navigationtool";
NSString * const kInfoToolIdentifier = @"com.apimac.inotepad.infotool";
NSString * const kLockToolIdentifier = @"com.apimac.inotepad.locktool";
NSString * const kDefaultStyleToolIdentifier = @"com.apimac.inotepad.defaultstyletool";
NSString * const kTextSizeToolIdentifier = @"com.apimac.inotepad.textsizetool";
NSString * const kSpellCheckToolIdentifier = @"com.apimac.inotepad.spellchecktool";
NSString * const kPrintToolIdentifier = @"com.apimac.inotepad.printtool";
NSString * const kShareToolIdentifier = @"com.apimac.inotepad.sharetool";
NSString * const kRulerToolIdentifier = @"com.apimac.inotepad.rulertool";
NSString * const kFontsToolIdentifier = @"com.apimac.inotepad.fontstool";
NSString * const kColorsToolIdentifier = @"com.apimac.inotepad.colorstool";
NSString * const kShowInListToolIdentifier = @"com.apimac.inotepad.showinlisttool";
NSString * const kTagsToolIdentifier = @"com.apimac.inotepad.tagstool";
NSString * const kImageToolIdentifier = @"com.apimac.inotepad.imagetool";
NSString * const kZoomToolIdentifier = @"com.apimac.inotepad.zoomtool";

NSString * const kToolbarConfigurationKey = @"NSToolbar Configuration";
NSString * const kToolbarDefaultItemIdentifiersKey = @"TB Default Item Identifiers";
NSString * const kToolbarItemIdentifiersKey = @"TB Item Identifiers";

NSString * const kToolbarInsertionPreferredLocationKey = @"Location";
NSString * const kToolbarInsertionPreferredAdjacentIdentifierKey = @"AdjacentIdentifier";
NSString * const kToolbarInsertionPreferBeforeKey = @"Before";

// Notes list handling
NSString * const kNoteTitleColumnIdentifier = @"noteTitle";
NSString * const kNoteCreatedColumnIdentifier = @"noteCreated";
NSString * const kNoteModifiedColumnIdentifier = @"noteModified";
// Preferences constants
NSString * const kGeneralPane = @"GeneralPane";
NSString * const kUpdatesPane = @"UpdatesPane";
NSString * const kRegistrationPane = @"RegistrationPane";
NSString * const kAppStorePane = @"AppStorePane";
NSString * const kTimesLaunched = @"MenuIDS";  // hide this info with fake name
NSString * const kTimesCreated = @"ItemIDS";  // hide this info with fake name
NSString * const kShowWelcomeKey = @"ShowWelcome";
NSString * const kNumberPagesWhenPrinting = @"NumberPagesWhenPrinting";
NSString * const kTopBottomPrintMargins = @"TopBottomPrintMargins";
NSString * const kLeftRightPrintMargins = @"LeftRightPrintMargins";
NSString * const kRulerUnitsKey = @"RulerUnits";
NSString * const kRulerUnitsChangeNotification = @"RulerUnitsChanged";
NSString * const kDefaultFontKey = @"DefaultFont";
NSString * const kDefaultFontColorKey = @"DefaultFontColor";
NSString * const kDefaultParagraphStyleKey = @"DefaultParagraphStyle";
NSString * const kDefaultFontChangeNotification = @"DefaultFontChanged";
NSString * const kSelectedPaneKey = @"SelectedPane";
NSString * const kExportFileTypeKey = @"ExportFileType";
NSString * const kExportFileEncodingKey = @"ExportFileEncoding";
NSString * const kExportAddExtensionKey = @"ExportAddExtension";
NSString * const kAlternateRowsInNotesListKey = @"AlternateRowsInNotesListKey";
// zoom constants
NSString * const kMagnifyTextViewNotification = @"MagnifyTextView";
// keys for the zoom notification object
NSString * const kTextViewKey = @"textView";
NSString * const kZoomFactorKey = @"zoomFactor";

#ifndef XSTORE

// registration
NSString * const kUserName = @"userName";
NSString * const kPref = @"pref";

// version check
NSString * const kSkipUpdateVersion = @"SkipUpdateVersion";
NSString * const kAutoCheckForUpdates = @"AutoCheckForUpdates";
NSString * const kLastUpdatesCheck = @"LastUpdatesCheck";

#elif defined XSTORE_LITE

#ifdef XSTORE_INAPP

NSString * const iNotepadActivation = @"iNotepadProFeatures";

#else

NSString * const iNotepadActivation = @"iNotepadLiteToPro";

#endif

NSString * const kAppStoreStatusChangeNotification = @"AppStoreStatusChangeNotification";

#endif // !XSTORE

+ (BOOL)isCool
{
    NPDocumentController *controller = (NPDocumentController *)[NSDocumentController sharedDocumentController];
    return controller.isCool;
}

+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error
{
    
    if (!regexString) {
        // no string is of course not valid
        return NO;
    }
    
    //try to build a regex object, if it fails it will be nil and fill the passed error info
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regexString
                                                                           options:0
                                                                             error:error];
    
    if (!regex) {
        return NO;
    }

    return YES;
    
}

+ (NSString *)guessRegex:(NSString *)regexString
{
    // somewhat primitive attempt to guess a valis regex pattern from a passed string
    
    // replace the pipe (logical or) character with a dot so it can be used as component separator
    NSString *guessedRegex = [regexString stringByReplacingOccurrencesOfString:@"|" withString:@"."];
    // build an array containing the components in the string which are separated by a punctuation character
    NSArray *components = [guessedRegex componentsSeparatedByCharactersInSet:[NSCharacterSet punctuationCharacterSet]];
    // remove the empty strings from the array
    components = [components filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", @""]];
    // build the string by joining the components with the pipe (logical or) character
    guessedRegex = [components componentsJoinedByString:@"|"];

    return guessedRegex;
    
}

+ (BOOL)indexValid:(NSInteger)index inRange:(NSRange)range
{
	
	if (!(NSEqualRanges(range, NSNotFoundRange))) {
        // got a valid range, return YES if index is within its bounds
		return (index >= range.location) && (index < range.location + range.length);
	}
	
	return NO;
	
}

+ (BOOL)fileIsInvisibleAtPath:(NSString *)itemPath
{
	
	if (itemPath) {
        // got a path, get the correspondign URL
        NSURL *fileURL = [NSURL fileURLWithPath:itemPath];
        
        if (fileURL) {
            // got an URL, look for the hidden resource info
            NSNumber *value;
            if ([fileURL getResourceValue:&value
                                   forKey:NSURLIsHiddenKey
                                    error:nil]) {
                return [value boolValue];
            }
        }

    }
    
    return NO;

}

+ (NSString *)realHomeDirectory
{
    
    return [@"/Users/" stringByAppendingString:NSUserName()];
    
}

+ (NSString *)stringByAbbreviatingWithTildeInPath:(NSString *)itemPath
{
    
    return [itemPath stringByReplacingOccurrencesOfString:[[self class] realHomeDirectory] withString:@"~"];
    
}

+ (NSManagedObject *)getManagedObject:(NSManagedObject *)object inContext:(NSManagedObjectContext *)context
{
    
    // get the coordinator of the wanted context
    NSPersistentStoreCoordinator *coordinator = context.persistentStoreCoordinator;
    // get the URI identifier of the passed object
    NSURL *URI = object.objectID.URIRepresentation;
    // ask the coordinator for the ID of the object corresponding to the URI
    NSManagedObjectID *ID = [coordinator managedObjectIDForURIRepresentation:URI];
    // ask the context for an existing object with that ID
    NSManagedObject *contextObject = [context existingObjectWithID:ID error:nil];
    
    // return the object instance within the wanted context or nil if it doesn't exist
    return contextObject;
    
}

+ (NSArray *)getManagedObjects:(NSArray *)objects inContext:(NSManagedObjectContext *)context
{
    
    // init an empty array
    NSMutableArray *contextObjects = [NSMutableArray arrayWithCapacity:objects.count];
    // iterate the objects in the passed array
    for (NSManagedObject *obj in objects) {
        // try to get each object within the passed context
        NSManagedObject *contextObject = [self getManagedObject:obj inContext:context];
        if (contextObject) {
            // got it, add it to the array
            [contextObjects addObject:contextObject];
        }
    }
    
    // return an immutable copy of the new array contaning the objects in the wanted context, if any
    return [NSArray arrayWithArray:contextObjects];
    
}

static NPMessagePopoverController *_controller;

+ (NPMessagePopoverController *)messagePopoverController
{
    
    @synchronized(self) {
        return _controller;
    }
    
    
}

+ (void)setMessagePopoverController:(NPMessagePopoverController *)controller
{
    
    @synchronized(self) {
        _controller = controller;
    }
    
    
}

+ (void)showMessagePopover:(NSString *)message fromView:(NSView *)view inFrame:(NSRect)frame
{
    
    NPMessagePopoverController *controller = [self messagePopoverController];
    
    if (!controller) {
        controller = [[NPMessagePopoverController alloc] init];
        [self setMessagePopoverController:controller];
    }

//    [self closeMessagePopover];
//
//    // init a new message popover controller
//    NPMessagePopoverController *controller = [[NPMessagePopoverController alloc] init];
//    [self setMessagePopoverController:controller];

    // ask it to do its job
    [controller showMessage:message fromView:view inFrame:frame];
    
}

+ (void)closeMessagePopover
{

    NPMessagePopoverController *controller = self.messagePopoverController;
    
    if (controller) {
        [controller closePopover];
    }
    
}

+ (NSImage *)pulldownArrowWithImage:(NSImage *)image
{
    // add a down arrow to the right of the passed image to advertise the presence of a pulldown menu
    // get an arrow template, this one is facing left
    NSImage *arrow = [NSImage imageNamed:NSImageNameLeftFacingTriangleTemplate];
    
    // width of the original image
    CGFloat imageWidth = image.size.width;
    // width of the arrow
    CGFloat arrowWidth = arrow.size.width;
    // height of the arrow
    CGFloat arrowHeight = arrow.size.height;
    // width of the final image adding the widht of the arrow image
    CGFloat width = imageWidth + arrowWidth;
    // height of the final image
    CGFloat height = image.size.height;
    
    // create an rgb color space
    CGColorSpaceRef colorSpace = CGColorSpaceCreateWithName(kCGColorSpaceGenericRGB);
    
    // set up a graphic context to draw the rotated arrow
    CGContextRef context = CGBitmapContextCreate(NULL, arrowWidth, arrowHeight, 8, 0, colorSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    
    // we need to rotate the arrow since Apple doesn't provide a down arrow template

    // First we translate the context such that the 0,0 location is at the center of the bounds
	CGContextTranslateCTM(context, arrowWidth/2.0f, arrowHeight/2.0f);
	
	// Then we rotate the context of 90°, converting our angle from degrees to radians
	CGContextRotateCTM(context, 90 * M_PI / 180.0f);
	
	// Finally we have to restore the center position
	CGContextTranslateCTM(context, -arrowWidth/2.0f, -arrowHeight/2.0f);

    // create the rect for drawing the arrow image
    CGRect imageRect = CGRectMake(0, 0, arrowWidth, arrowHeight);

    // draw the downward arrow
    CGContextDrawImage(context, imageRect, [arrow CGImageForProposedRect:NULL context:nil hints:nil]);

    // get the arrow into an image reference
    CGImageRef imageRef = CGBitmapContextCreateImage(context);
    
    // release the graphic contect
    CGContextRelease(context);
    
    // create a new contxt to draw the composed image
    context = CGBitmapContextCreate(NULL, width, height, 8, 0, colorSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    
    // Now we can release the color space
    CGColorSpaceRelease(colorSpace);
    
    if (image) {
        // the passed image is not nil
        
        // Setup the original image size
        imageRect.size.width = imageWidth;
        imageRect.size.height = height;
        
        // And draw the original image.
        CGContextDrawImage(context, imageRect, [image CGImageForProposedRect:NULL context:nil hints:nil]);

    }
    
	// Setup the arrow size, we want it almost half its original size
	imageRect.size.width = arrowWidth * 0.55;
	imageRect.size.height = arrowHeight * 0.55;
	
	// Position the arrow image such that it is centered in the right portion of the final image
	imageRect.origin.x = imageWidth + (arrowWidth - imageRect.size.width) / 2.0f;
    // Position the arrow image all the way to the bottom
	imageRect.origin.y = 0;
    
	// Now draw the arrow image.
	CGContextDrawImage(context, imageRect, imageRef);
    
    // Release the arrow image reference
    CGImageRelease(imageRef);
    // create the final image reference
    imageRef = CGBitmapContextCreateImage(context);
    // use it to create an NSImage
    NSImage *composedImage = [[NSImage alloc] initWithCGImage:imageRef size:NSZeroSize];
    
    // release the image reference
    CFRelease(imageRef);
    // release the graphic context
    CFRelease(context);
    
    // return the final image
    return composedImage;
    
}

+ (CGFloat)normalizedFactor:(CGFloat)factor quantum:(CGFloat)quantum
{
    NSInteger intFactor = (NSInteger)(factor * 100);
    NSInteger intQuantum = (NSInteger)(quantum * 100);
    NSInteger remainder = intFactor % intQuantum;
    if (remainder > 0) {
        return (CGFloat)(intFactor - remainder) / 100.0;
    }
    return factor;
}

@end

@implementation NPTagMessenger

- (id)initWithTag:(NSInteger)tag
{
    
    self = [super init];
    
    if (self) {
        
        self.tag = tag;
        
    }
    
    return self;
    
}

@end

@implementation NPObjectMessenger

- (id)initWithObject:(id)object
{
    
    self = [super init];
    
    if (self) {
        
        self.representedObject = object;
        
    }
    
    return self;
    
}

@end
