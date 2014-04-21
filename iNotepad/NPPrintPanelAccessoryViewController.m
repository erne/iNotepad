//
//  NPPrintPanelAccessoryViewController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPrintPanelAccessoryViewController.h"

@interface NPPrintPanelAccessoryViewController ()

/*!
 Private property to store the view to be printed.
 */
@property (unsafe_unretained) NSView *printView;

@end

/*!
 Observation context constant to signal a change in the page numbering setting.
 */
static void* const KVO_CONTEXT_PAGE_NUMBERING_CHANGED = (void *)@"KVO_CONTEXT_PAGE_NUMBERING_CHANGED";

/*!
 Observation context constant to signal a change in the top/bottom margins setting.
 */
static void* const KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED = (void *)@"KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED";

/*!
 Observation context constant to signal a change in the left/right margins setting.
 */
static void* const KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED = (void *)@"KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED";

@implementation NPPrintPanelAccessoryViewController

- (NSString *)nibName
{
    
    return @"NPPrintPanelAccessoryView";
    
}

- (id)initWithPrintView:(NSView *)aView
{

    self = [super init];
    if (self) {
        // store the view to be printed
        self.printView = aView;
        
        // get the user defaults
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        
        // observe them for changes in the print settings
        [defaults addObserver:self
                   forKeyPath:kNumberPagesWhenPrinting
                      options:NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_PAGE_NUMBERING_CHANGED];

        [defaults addObserver:self
                   forKeyPath:kTopBottomPrintMargins
                      options:NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED];

        [defaults addObserver:self
                   forKeyPath:kLeftRightPrintMargins
                      options:NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew
                      context:KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED];

    }
    
    return self;
    
}

- (void)dealloc
{
    
    // get the user defaults
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    // remove the observations for changes in the print settings
    [defaults removeObserver:self
                  forKeyPath:kNumberPagesWhenPrinting
                     context:KVO_CONTEXT_PAGE_NUMBERING_CHANGED];
    
    [defaults removeObserver:self
               forKeyPath:kTopBottomPrintMargins
                  context:KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED];
    
    [defaults removeObserver:self
               forKeyPath:kLeftRightPrintMargins
                  context:KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED];
    
    // nil the printView (unsafe_unretained)
    self.printView = nil;
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_PAGE_NUMBERING_CHANGED) {
        // page numbering setting changed, update it in our print info
        [self setPageNumbering:[change[NSKeyValueChangeNewKey] boolValue]];
    }
    
    if (context == KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED) {
        // top/bottom margins setting changed, update it in our print info
        [self setTopBottomMargins:[change[NSKeyValueChangeNewKey] floatValue]];
    }
    
    if (context == KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED) {
        // left/right margins setting changed, update it in our print info
        [self setLeftRightMargins:[change[NSKeyValueChangeNewKey] floatValue]];
    }
    
}

- (void)setPageNumbering:(BOOL)flag {
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
    NSPrintInfo *printInfo = [self representedObject];
    // set its header and footer option
    [[printInfo dictionary] setObject:@(flag) forKey:NSPrintHeaderAndFooter];
}

- (BOOL)pageNumbering {
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
    NSPrintInfo *printInfo = [self representedObject];
    // get its header and footer option
    return [[[printInfo dictionary] objectForKey:NSPrintHeaderAndFooter] boolValue];
}

- (void)setTopBottomMargins:(CGFloat)value
{
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
    NSPrintInfo *printInfo = [self representedObject];
    // set its top and bottom margin values
    [printInfo setTopMargin:value];
	[printInfo setBottomMargin:value];

    // get a frame representing the area to be printed
	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
	// this change will affect the printview frame, also needed for preview
	[self.printView setFrame:frameRect];
    
}

- (CGFloat)TopBottomMargins
{
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
	NSPrintInfo *printInfo = [self representedObject];
    // get its top margin value, it should be equal to the bottom margin
	return [printInfo topMargin];
}

- (void)setLeftRightMargins:(CGFloat)value
{
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
    NSPrintInfo *printInfo = [self representedObject];
    // set its left and right margin values
    [printInfo setLeftMargin:value];
	[printInfo setRightMargin:value];

    // get a frame representing the area to be printed
    NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
	// this change will affect the printview frame, also needed for preview
	[self.printView setFrame:frameRect];
}

- (CGFloat)LeftRightMargins
{
    // our represented object has been set to the print info when we added the accessory view to the print panel
    // get it
	NSPrintInfo *printInfo = [self representedObject];
    // get its left margin value, it should be equal to the right margin
	return [printInfo leftMargin];
}

#pragma mark - Print Panel Accessorizing protocol

- (NSSet *)keyPathsForValuesAffectingPreview {
	// tell the preview to observe these values, but seems to work correctly only for LeftRightMargins
    return [NSSet setWithObjects:@"pageNumbering", @"TopBottomMargins", @"LeftRightMargins", nil];
}

/* This enables Notepad-specific settings to be displayed in the Summary pane of the print panel
 */
- (NSArray *)localizedSummaryItems {
    // the array of dictionary objects used to display a print settings summary
    
    return @[@{NSPrintPanelAccessorySummaryItemNameKey: NSLocalizedStringFromTable(@"Header and Footer", @"PrintPanelAccessory", @"Print panel summary item title for whether header and footer (page number, date, document title) should be printed"),
               NSPrintPanelAccessorySummaryItemDescriptionKey: [self pageNumbering] ? NSLocalizedStringFromTable(@"On", @"PrintPanelAccessory", @"Print panel summary value when header and footer printing is on") : NSLocalizedStringFromTable(@"Off", @"PrintPanelAccessory", @"Print panel summary value when header and footer printing is off")},
             @{NSPrintPanelAccessorySummaryItemNameKey: NSLocalizedStringFromTable(@"Top and Bottom margins", @"PrintPanelAccessory", @"Print panel summary item title for Top and Bottom margins value"),
               NSPrintPanelAccessorySummaryItemDescriptionKey: [NSNumber numberWithInteger:[self TopBottomMargins]]},
             @{NSPrintPanelAccessorySummaryItemNameKey: NSLocalizedStringFromTable(@"Left and Right margins", @"PrintPanelAccessory", @"Print panel summary item title for Left and Right margins value"),
               NSPrintPanelAccessorySummaryItemDescriptionKey: [NSNumber numberWithInteger:[self LeftRightMargins]]}];
    
}


@end
