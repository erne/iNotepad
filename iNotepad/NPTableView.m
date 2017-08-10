//
//  NPTableView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPTableView.h"
//#import "NPTableRowPasteboardItem.h"

@implementation NPTableView

@dynamic delegate;

- (void)dealloc
{
    
    // let go the views used for tab navigation
    self.nextTabView = nil;
    self.previousTabView = nil;
    
}

#pragma mark - Restoration methods

- (NSString *)saveColumnsString
{
	
    // create an empty string
	NSString *saveString = @"";
	
	for (NSTableColumn *aColumn in self.tableColumns) {
		// for each colum make within curly brackets a comma separated string representing the identifier and the width of the column
		saveString = [saveString stringByAppendingFormat:@"{%@, %f}", [aColumn identifier], [aColumn width]];
		
	}
    
	return saveString;
	
}

- (void)setColumns:(NSString *)columnsSaveString
{
	
	if (!columnsSaveString) {
        // make sure we have a string to play with
		return;
	}
	
    // init a column
	NSTableColumn *aColumn;
    // init a string for the column identifier
	NSString *colIdentifier;
    // init a CGfloat (aka double) for the column width
	CGFloat colWidth;
    // init two integers for the column position
	NSInteger colPosition = 0, newPosition = 0;
	
	NSScanner *theScanner = [NSScanner scannerWithString:columnsSaveString];
	
	while (![theScanner isAtEnd]) {
		// scan the column data into proper vars
		if ([theScanner scanString:@"{" intoString:NULL] &&
			[theScanner scanUpToString:@"," intoString:&colIdentifier] &&
			[theScanner scanString:@"," intoString:NULL] &&
			[theScanner scanDouble:&colWidth] &&
			[theScanner scanString:@"}" intoString:NULL])
		{
			// get the column
			aColumn = [self tableColumnWithIdentifier:colIdentifier];
            if (aColumn) {
                // get current position
                colPosition = [self columnWithIdentifier:colIdentifier];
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

- (void)keyDown:(NSEvent *)theEvent
{
    
    // get the characters in the event and ignore the modifiers
    NSString *characters = theEvent.charactersIgnoringModifiers;
    
    if (characters.length > 0) {
        // make sure we have only one character passed by the event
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
            // we have to override the default tab editing behavior
            if (key == NSTabCharacter) {
                if (self.nextTabView) {
                    // we have a nextTabView set
                    [self.window makeFirstResponder:self.nextTabView];
                } else {
                    // we have a nextTabView set
                    [self.window makeFirstResponder:self.nextKeyView];
                }
                return;
            } else if (key == NSBackTabCharacter) {
                if (self.previousTabView) {
                    // we have a previousTabView set
                    [self.window makeFirstResponder:self.previousTabView];
                } else {
                    // we have a nextTabView set
                   [self.window makeFirstResponder:self.previousKeyView];
                }
                return;
            }

        }

    }

    // we didn't handle the event, let super handle it
    [super keyDown:theEvent];

}

- (void)cancelOperation:(id)sender
{
    
    // let super do its job
    [super cancelOperation:sender];
    
    if (self.selectionHighlightStyle != NSTableViewSelectionHighlightStyleSourceList) {
        // not a source list, all right
        return;
    }
    
    // another bug for view based tableview in source list mode
    NSTableCellView *tableCellView = [self viewAtColumn:0 row:self.selectedRow makeIfNecessary:YES];
    NSString *currentValue = [tableCellView.objectValue valueForKey:@"categoryName"];
    NSString *displayedValue = tableCellView.textField.stringValue;
    
    if (currentValue != displayedValue) {
        // user canceled the edit but the diplayed value has not been correctly reverted to the object value
        tableCellView.textField.stringValue = currentValue;
    }
    
}

- (NSDragOperation)draggingSession:(NSDraggingSession *)session
sourceOperationMaskForDraggingContext:(NSDraggingContext)context
{
    
    switch (context) {
        case NSDraggingContextOutsideApplication:
            
            return NSDragOperationCopy;
            break;
            
            case NSDraggingContextWithinApplication:
            default:
            
            return NSDragOperationEvery;
            break;
    }
    
}

@end
