//
//  NPCategoriesScrollView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-10-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoriesScrollView.h"

@implementation NPCategoriesScrollView

- (NSRect)documentVisibleRect
{
    NSRect visibleRect = [super documentVisibleRect];
    
    visibleRect.origin.y += 30;
    visibleRect.size.height -= 30;
    
    return visibleRect;
    
}

@end
