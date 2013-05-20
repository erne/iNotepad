//
//  NPTableView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableView.h"

@implementation NPTableView

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

//- (void)dealloc
//{
//    
//    self.nextTabView = nil;
//    self.previousTabView = nil;
//    
//}

#pragma mark - Restoration methods

- (NSString *)saveColumnsString
{
	
	NSString *saveString = @"";
	
	for (NSTableColumn *aColumn in self.tableColumns) {
		
		saveString = [saveString stringByAppendingFormat:@"{%@, %f}", [aColumn identifier], [aColumn width]];
		
	}
    
	return saveString;
	
}

- (void)setColumns:(NSString *)columnsSaveString
{
	
	if (!columnsSaveString) {
		return;
	}
	
	//NSLog(@"ColumnsSaveString: %@", columnsSaveString);
	
	NSTableColumn *aColumn;
	NSString *colIdentifier;
	float colWidth;
	NSInteger colPosition = 0, newPosition = 0;
	
	NSScanner *theScanner = [NSScanner scannerWithString:columnsSaveString];
	
	while (![theScanner isAtEnd]) {
		// scan the column data into proper vars
		if ([theScanner scanString:@"{" intoString:NULL] &&
			[theScanner scanUpToString:@"," intoString:&colIdentifier] &&
			[theScanner scanString:@"," intoString:NULL] &&
			[theScanner scanFloat:&colWidth] &&
			[theScanner scanString:@"}" intoString:NULL])
		{
			// get the column
			aColumn = [self tableColumnWithIdentifier:colIdentifier];
            if (aColumn) {
                // get current position
                colPosition = [self columnWithIdentifier:colIdentifier];
                //NSLog(@"Setting column: %@ with identfier: %@ to width: %f at position: %d", aColumn, colIdentifier, colWidth, newPosition);
                // set the width
                [aColumn setWidth:colWidth];
                if (colPosition != newPosition  && newPosition < self.tableColumns.count) {
                    // change position if required
                    [self moveColumn:colPosition toColumn:newPosition];
                }
            }
			newPosition++;
		}
	}
	
}

//- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
//{
//    
//    NSLog(@"Skipping table state encoding");
//    
//    //    [super encodeRestorableStateWithCoder:coder];
//    //
//    //    NSLog(@"Window state: %@", [coder _blobForCurrentObject]);
//
//}

//- (BOOL)acceptsFirstResponder
//{
//    
//    if (self.disableTabEditing) {
//        [self display];
//        return YES;
//    }
//    
//    return [super acceptsFirstResponder];
//    
//}

- (void)keyDown:(NSEvent *)theEvent
{
    
    if (self.disableTabEditing) {
        NSString *characters = theEvent.characters;
        if (characters.length > 0) {
            unichar key = [characters characterAtIndex:0];
            if (key == NSTabCharacter) {
                [self.window makeFirstResponder:self.nextTabView];
                return;
            } else if (key == NSBackTabCharacter) {
                [self.window makeFirstResponder:self.previousTabView];
                return;
            }
        }
    }
    
    [super keyDown:theEvent];
    
}

//- (NSView *)nextKeyView
//{
//    
////    NSView *view = [super nextKeyView];
////    
////    NSLog(@"Next key view for %@: %@", self, view);
////    
////    return view;
//  
////    if (!self.nextTabView) {
////        return [super nextKeyView];
////    }
//
//    // override with our settings
//    return self.nextTabView;
//    
//}

//- (NSView *)previousKeyView
//{
//    
////    NSLog(@"Previous Key View: %@", [super previousKeyView]);
////    
////    if (!self.previousTabView) {
////        return [super previousKeyView];
////    }
//
//    // override with our settings
//    return self.previousTabView;
//    
//}

//- (void)_primitiveSetNextKeyView:(NSView *)next
//{
// 
//    NSLog(@"Primitive Setting next key view for %@: %@", self, next);
//    
//    if ([next isKindOfClass:[NSScroller class]]) {
//        NSLog(@"WARNING! SETTING A SCROLLER AS NEXT KEYVIEW");
//    }
//    
//    [super performSelector:@selector(_primitiveSetNextKeyView:) withObject:next];
//
//}

//- (void)setNextKeyView:(NSView *)next
//{
//    
//    NSLog(@"Setting next key view for %@: %@", self, next);
//    
//    [super setNextKeyView:next];
//
////    NSLog(@"Next key view set for %@: %@", self, self.nextKeyView);
//
//}

//- (void)insertBacktab:(id)sender
//{
//    
//    NSLog(@"Backtab from: %@", sender);
//
//}

@end
