//
//  NPNoteTableCellView.m
//  iNotepad
//
//  Created by Erne on 30-12-19.
//  Copyright © 2019 Ernesto Giannotta. All rights reserved.
//

#import "NPNoteTableCellView.h"

@implementation NPNoteTableCellView

- (NSArray<NSDraggingImageComponent *> *)draggingImageComponents
{
    NSMutableArray *components = [super.draggingImageComponents mutableCopy];
    NSDraggingImageComponent *imageComponent = components[0];
    NSRect labelFrame = imageComponent.frame;
    imageComponent.frame = NSMakeRect(labelFrame.origin.x + 21, labelFrame.origin.y, labelFrame.size.width, labelFrame.size.height);
    
    NSImage *image;
    
    imageComponent = [NSDraggingImageComponent draggingImageComponentWithKey:NSDraggingImageComponentIconKey];
    image = [NSImage imageNamed:@"Note"];
    NSRect imageFrame = NSMakeRect(3, (labelFrame.size.height - image.size.height) / 2, image.size.width, image.size.height);
    imageComponent.frame = imageFrame;
    imageComponent.contents = image;
    [components addObject:imageComponent];
    
    return components;
}

@end
