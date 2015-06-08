//
//  NPBottomTableViewBoxView.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPBottomTableViewBoxView.h"

@interface NPBottomTableViewBoxView ()

- (void)windowBecomeMain:(NSNotification *)notification;
- (void)windowResignMain:(NSNotification *)notification;

@property (strong, nonatomic) NSColor *activeColor;
@property (strong, nonatomic) NSColor *inactiveColor;

@end

@implementation NPBottomTableViewBoxView

- (void)awakeFromNib
{

    // hard coded colors, good for OS 8 and 9... who knows for others ;-)
    self.activeColor = [NSColor colorWithDeviceHue:0.598 saturation:0.062 brightness:0.885 alpha:1.000];
    self.inactiveColor = [NSColor colorWithCalibratedHue:0.906 saturation:0.000 brightness:0.907 alpha:1.000];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(windowBecomeMain:)
                                                 name:NSWindowDidBecomeMainNotification
                                               object:self.window];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(windowResignMain:)
                                                 name:NSWindowDidResignMainNotification
                                               object:self.window];

}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)windowBecomeMain:(NSNotification *)notification
{
    
    self.fillColor = self.activeColor;
    
}

- (void)windowResignMain:(NSNotification *)notification
{
    
    self.fillColor = self.inactiveColor;
    
}

@end
