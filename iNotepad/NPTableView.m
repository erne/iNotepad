//
//  NPTableView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableView.h"

@implementation NPTableView

@dynamic delegate;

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

- (void)dealloc
{
    
    self.nextTabView = nil;
    self.previousTabView = nil;
    
}

//- (void)selectRowIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend
//{
//    
//    self.editing = NO;
//    
//    [super selectRowIndexes:indexes byExtendingSelection:extend];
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
    
    NSString *characters = theEvent.charactersIgnoringModifiers;
    
    if (characters.length > 0) {
        unichar key = [characters characterAtIndex:0];
        
        if (key == NSDeleteCharacter ||
            key  == NSDeleteCharFunctionKey ||
            key == NSDeleteCharFunctionKey ||
            key == NSBackspaceCharacter) {
            // a delete key
            if ([self.delegate respondsToSelector:@selector(deleteSelectionInTableView:)]) {
                [self.delegate deleteSelectionInTableView:self];
                return;
            }
            
        } else if (self.disableTabEditing) {
            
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

//- (void)editColumn:(NSInteger)columnIndex row:(NSInteger)rowIndex withEvent:(NSEvent *)theEvent select:(BOOL)flag
//{
//    
//	if (self.disableDoubleClickEditing && [theEvent type] == NSLeftMouseDown && [theEvent clickCount] > 1) {
//		// we don't want to initiate an edit with double click
//		if ([self.delegate respondsToSelector:@selector(doubleClickAtRow:column:)]) {
//			// if our delegate handles the double click, tell him
//			[self.delegate doubleClickAtRow:rowIndex column:columnIndex];
//		}
//		return;
//	}
//	
//	[super editColumn:columnIndex row:rowIndex withEvent:theEvent select:flag];
//	
//}

- (void)cancelOperation:(id)sender
{
    
    [super cancelOperation:sender];

//    self.editing = NO;
    
    if (self.selectionHighlightStyle != NSTableViewSelectionHighlightStyleSourceList) {
        return;
    }
    
    // another bug for view based tableview in source list mode
    NSTableCellView *tableCellView = [self viewAtColumn:0 row:self.selectedRow makeIfNecessary:YES];
    NSString *currentValue = [tableCellView.objectValue valueForKey:@"categoryName"];
    NSString *displayedValue = tableCellView.textField.stringValue;
    
    if (currentValue != displayedValue) {
        tableCellView.textField.stringValue = currentValue;
    }
    
    
}

//- (BOOL)validateProposedFirstResponder:(NSResponder *)responder forEvent:(NSEvent *)event
//{
//
//    BOOL valid = [super validateProposedFirstResponder:responder forEvent:event];
//    
//    NSInteger row = [self rowForView:(NSView *)responder];
//    if (valid && (row != self.selectedRow)) {
//        NSResponder *firstResponder = self.window.firstResponder;
//        if ([firstResponder isKindOfClass:[NSTextView class]]) {
//            id delegate = [(NSTextView *)firstResponder delegate];
//            if (delegate == responder) {
//                [self.window makeFirstResponder:self];
//            }
//        }
////        valid = NO;
//    }
//    
//    return valid;
//    
//}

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

#pragma mark - Text Field Delegate

//- (void)textDidBeginEditing:(NSNotification *)notification
//{
//    
//    self.editing = YES;
//    
//}

@end
