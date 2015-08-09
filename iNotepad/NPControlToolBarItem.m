//
//  NPControlToolBarItem.m
//  iNotepad
//
//  Created by Erne on 26-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPControlToolBarItem.h"

@interface NPControlToolBarItem ()

- (void)setMenu;

@end

@implementation NPControlToolBarItem

NSString * const kIdentifier = @"identifier";
NSString * const klabel = @"label";
NSString * const kPaletteLabel = @"paletteLabel";
NSString * const kAction = @"action";
NSString * const kView = @"view";

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
    if (self.menuFormRepresentation.target != self) {
        // already got our menu, move on
        return;
    }
   
    [self setMenu];
    
}

- (void)setMenu
{
    
    // create our own menu representation
    NSMenuItem *menuItem = [[NSMenuItem alloc] initWithTitle:self.label
                                                      action:self.action
                                               keyEquivalent:@""];
    
    // get our control
    NSControl *control = (NSControl *)self.view;
    // check for a menu attached to control
    NSMenu *submenu = control.menu;
    
    if (submenu) {
        
        [menuItem setSubmenu:submenu];
        
    } else {
        
        menuItem.target = self.target;
        
    }
    
    self.menuFormRepresentation = menuItem;

}

- (id)initWithDescritption:(NSDictionary *)itemDescritption
{
    
    if (self = [super initWithItemIdentifier:itemDescritption[kIdentifier]]) {
        self.view = itemDescritption[kView];
        self.label = itemDescritption[klabel];
        self.paletteLabel = itemDescritption[kPaletteLabel];
        self.action = NSSelectorFromString(itemDescritption[kAction]);
        
        [self setMenu];
    }
    
    
    return self;
    
}

- (void)validate
{
    
    BOOL enabled = YES;
	
    id target = [self target];
    
    if (!target) {
        
        target = [NSApp targetForAction:[self action] to:self.target from:self];
        
    }
    
    if (!target) {
        
        enabled = NO;
        
    } else if ([target respondsToSelector:@selector(validateToolbarItem:)]) {
        
        // if our target implements the validateToolbarItem method
        // call it ourselves since it is called automatically by toolbar only for image items
        enabled = [target validateToolbarItem:self];
        
    }
    
    
    [self setEnabled:enabled];
    
}

- (id)representedObject
{
    // get our control
    NSControl *control = (NSControl *)self.view;
    NSCell *cell = control.cell;

    return [cell representedObject];
    
}

- (void)setRepresentedObject:(id)object
{
    // get our control
    NSControl *control = (NSControl *)self.view;
    NSCell *cell = control.cell;
    
    [cell setRepresentedObject:object];
    
}

@end
