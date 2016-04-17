//
//  NPTokenField.m
//  iNotepad
//
//  Created by Erne on 15-03-16.
//  Copyright © 2016 Ernesto Giannotta. All rights reserved.
//

#import "NPTokenField.h"

@implementation NPTokenField

#pragma mark - Dragging destination

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender
{
    
    if (self == [sender draggingSource]) {
        return NSDragOperationNone;
    }
    
    return [super draggingEntered:sender];
    
}

- (NSDraggingSession *)beginDraggingSessionWithItems:(NSArray<NSDraggingItem *> *)items event:(NSEvent *)event source:(id<NSDraggingSource>)source
{
    return nil;
}

@end
