//
//  NPAboutPanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPAboutPanelController.h"
#import "NPFadingCap.h"

@interface NPAboutPanelController ()

/*!
 Private utility method to set up the text to be scrolled, this implementation will format the version string and add as much blank lines as fit the text view.
 */
- (void)adjustTextToScroll;

/*!
 Private utility method to start the scrolling animation.
 */
- (void)startScrollingAnimation;

/*!
 Private utility method to stop the scrolling animation.
 */
- (void)stopScrollingAnimation;

/*!
 Private utility method to scroll one step.
 */
- (void)scrollOneUnit;

/*!
 Private utility method to scroll the passed amount.
 */
- (void)setScrollAmount:(float)newAmount;

/*!
 Private property holding the timer used to animate the scroll.
 */
@property (strong) NSTimer *scrollingTimer;

/*!
 Private property holding the current scroll position.
 */
@property CGFloat currentScrollAmount;

/*!
 Private property holding the maximum scroll available.
 */
@property CGFloat maxScrollAmount;

@end

//	Another approach would be to allow changing these through NSUserDefaults
#define	SCROLL_DELAY_SECONDS	0.03	// time between animation frames
#define SCROLL_AMOUNT_PIXELS	1.00	// amount to scroll in each animation frame

@implementation NPAboutPanelController

- (NSString *)windowNibName
{
    
    return @"NPAboutPanel";
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
	// set the title of the about window
	[[self window] setTitle:NSLocalizedString(@"About iNotepad", @"About iNotepad Title")];
	// set background of the window to white
    [[self window] setBackgroundColor:[NSColor textBackgroundColor]];

//    if (@available(macOS 10.13, *)) {
//        [[self window] setBackgroundColor:[NSColor colorNamed:@"AboutBackgroundColor"]];
//    } else {
//        // Fallback on earlier versions
//        [[self window] setBackgroundColor:[NSColor whiteColor]];
//    }

	// center the window
	[[self window] center];
	
	// tell the bottom cap that it must fade in
	self.bottomCap.bottomCap = YES;
	
	// if there's a text to scroll it needs to be padded with blank lines
	[self adjustTextToScroll];
	
	// start scrolling
	[self startScrollingAnimation];
	

}

- (void)showWindow:(id)sender
{
	
	if ([self isWindowLoaded]) {
		// if window is already loaded start animation right away
		[self startScrollingAnimation];
	}
	
	[super showWindow:sender];
	
}

#pragma mark - private methods

- (void)adjustTextToScroll
{
	
	if (!self.textToScroll) {
		return;
	}
	
	// get a mutable instance of the text to display
	NSMutableAttributedString *textToDisplay = [self.textToScroll mutableCopy];
	
	// look for the version placeholder
	NSRange versionRange = [[textToDisplay string] rangeOfString:@"<versionString>"];
	if (!NSEqualRanges(versionRange, NSNotFoundRange)) {
		// replace it with current version string
		[textToDisplay replaceCharactersInRange:versionRange withString:[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]];
	}
	
	// get the font attributes for the first character in text
	NSDictionary *fontAttributes = [textToDisplay fontAttributesInRange:NSMakeRange(0, 1)];
	// use this font for generating new lines
	NSFont *newLineFont = [fontAttributes objectForKey:NSFontAttributeName]; //[NSFont systemFontOfSize:[NSFont systemFontSize]];
	NSAttributedString *newLine = [[NSAttributedString alloc] initWithString: @"\n"
                                                                  attributes:fontAttributes];
	
	// calculate the height of the font used for the new lines
	float lineHeight = [newLineFont ascender] - [newLineFont descender];
	
	// divide the height of the scroll view by the new lines height to calculate the lines to add
	NSInteger blankLinesCount = ceilf([self.textScrollView bounds].size.height/lineHeight);
	
	// add new lines at the top
	for (NSInteger i = 0; i < blankLinesCount; i++)
		[textToDisplay insertAttributedString:newLine atIndex:0];
	
	// add new lines at the bottom
	for (NSInteger i = 0; i < blankLinesCount; i++)
		[textToDisplay appendAttributedString:newLine];
	
	// replace the text to scroll with this new text
	self.textToScroll = [[NSAttributedString alloc] initWithAttributedString:textToDisplay];
    
}

- (void)startScrollingAnimation
{
	
	if (self.scrollingTimer) {
        // timer already set
		return;
	}
    
    // set up the scrolling timer
	self.scrollingTimer = [NSTimer scheduledTimerWithTimeInterval:SCROLL_DELAY_SECONDS
                                                           target:self
                                                         selector:@selector(scrollOneUnit)
                                                         userInfo:nil
                                                          repeats:YES];
	
}

- (void)stopScrollingAnimation
{
	
	[self.scrollingTimer invalidate];
	self.scrollingTimer = nil;
	
}

- (void)scrollOneUnit
{
    
	self.currentScrollAmount += SCROLL_AMOUNT_PIXELS;
	
	[self setScrollAmount:self.currentScrollAmount];
    
}

- (void)setScrollAmount:(float)newAmount
{
	
	//	Scroll so that (0, amount) is at the upper left corner of the scroll view
    //	(in other words, so that the top 'newAmount' scan lines of the text
    //	 is hidden).
    [[self.textScrollView documentView] scrollPoint:NSMakePoint(0.0, newAmount)];
    
	if ([self.textScrollView documentVisibleRect].origin.y < newAmount) {
//        NSLog(@"origin of document visible rect: %f", [self.textScrollView documentVisibleRect].origin.y);
		self.currentScrollAmount = 0;
	}
	
	NSRect scrollViewFrame;
    
	//	Find where the scrollview’s bounds are, then convert to panel’s coordinates
	scrollViewFrame = [self.textScrollView bounds];
	scrollViewFrame = [[[self window] contentView] convertRect:scrollViewFrame  fromView:self.textScrollView];
	
	//	Redraw everything which overlaps it.
	[[[self window] contentView] setNeedsDisplayInRect:scrollViewFrame];
	
}

#pragma mark Window delegate
- (void)windowWillClose:(NSNotification *)notification
{
    
	// stop the scrolling when closed
	[self stopScrollingAnimation];
    
    [self.delegate controllerWillCloseWindow:self];
	
}

@end
