//
//  NPPrintPanelAccessoryViewController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPrintPanelAccessoryViewController.h"

@interface NPPrintPanelAccessoryViewController ()

@property (unsafe_unretained) NSView *printView;

@end

static void* const KVO_CONTEXT_PAGE_NUMBERING_CHANGED = (void *)@"KVO_CONTEXT_PAGE_NUMBERING_CHANGED";
static void* const KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED = (void *)@"KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED";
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
        self.printView = aView;
        
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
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
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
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
        [self setPageNumbering:[change[NSKeyValueChangeNewKey] boolValue]];
    }
    
    if (context == KVO_CONTEXT_TOP_BOTTOM_MARGIN_CHANGED) {
        [self setTopBottomMargins:[change[NSKeyValueChangeNewKey] floatValue]];
    }
    
    if (context == KVO_CONTEXT_LEFT_RIGHT_MARGIN_CHANGED) {
        [self setLeftRightMargins:[change[NSKeyValueChangeNewKey] floatValue]];
    }
    
}

- (void)setPageNumbering:(BOOL)flag {
    NSPrintInfo *printInfo = [self representedObject];
    [[printInfo dictionary] setObject:@(flag) forKey:NSPrintHeaderAndFooter];
	// a ugly hack to force previrew update, seems to respond correctly only after setting the left and right margins
//	float margin = [printInfo leftMargin];
//	[self setLeftRightMargins:margin + 10];
//	[self setLeftRightMargins:margin];
}

- (BOOL)pageNumbering {
    NSPrintInfo *printInfo = [self representedObject];
    return [[[printInfo dictionary] objectForKey:NSPrintHeaderAndFooter] boolValue];
}

- (void)setTopBottomMargins:(CGFloat)value
{
    NSPrintInfo *printInfo = [self representedObject];
    [printInfo setTopMargin:value];
	[printInfo setBottomMargin:value];
	// a ugly hack to force previrew update, seems to respond correctly only after setting the left and right margins
//	float margin = [printInfo leftMargin];
//	[self setLeftRightMargins:margin + 10];
//	[self setLeftRightMargins:margin];
	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
	// this change will affect the printview frame, also needed for preview
	[self.printView setFrame:frameRect];
}

- (CGFloat)TopBottomMargins
{
	NSPrintInfo *printInfo = [self representedObject];
	return [printInfo topMargin];
}

- (void)setLeftRightMargins:(CGFloat)value
{
    NSPrintInfo *printInfo = [self representedObject];
    [printInfo setLeftMargin:value];
	[printInfo setRightMargin:value];
	NSRect frameRect = NSRectFromCGRect(CGRectInset(NSRectToCGRect([printInfo imageablePageBounds]),
													[printInfo leftMargin],
													[printInfo topMargin]));
    
	// this change will affect the printview frame, also needed for preview
	[self.printView setFrame:frameRect];
}

- (CGFloat)LeftRightMargins
{
	NSPrintInfo *printInfo = [self representedObject];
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
    return [NSArray arrayWithObjects:
			[NSDictionary dictionaryWithObjectsAndKeys:
			 NSLocalizedStringFromTable(@"Header and Footer", @"PrintPanelAccessory", @"Print panel summary item title for whether header and footer (page number, date, document title) should be printed"), NSPrintPanelAccessorySummaryItemNameKey,
			 [self pageNumbering] ? NSLocalizedStringFromTable(@"On", @"PrintPanelAccessory", @"Print panel summary value when header and footer printing is on") : NSLocalizedStringFromTable(@"Off", @"PrintPanelAccessory", @"Print panel summary value when header and footer printing is off"), NSPrintPanelAccessorySummaryItemDescriptionKey,
			 nil],
			[NSDictionary dictionaryWithObjectsAndKeys:
			 NSLocalizedStringFromTable(@"Top and Bottom margins", @"PrintPanelAccessory", @"Print panel summary item title for Top and Bottom margins value"), NSPrintPanelAccessorySummaryItemNameKey,
			 [NSNumber numberWithInteger:[self TopBottomMargins]], NSPrintPanelAccessorySummaryItemDescriptionKey, // convert floats to integer for user display purpose
			 nil],
            [NSDictionary dictionaryWithObjectsAndKeys:
             NSLocalizedStringFromTable(@"Left and Right margins", @"PrintPanelAccessory", @"Print panel summary item title for Left and Right margins value"), NSPrintPanelAccessorySummaryItemNameKey,
             [NSNumber numberWithInteger:[self LeftRightMargins]], NSPrintPanelAccessorySummaryItemDescriptionKey, // convert floats to integer for user display purpose
             nil],
            nil];
}


@end
