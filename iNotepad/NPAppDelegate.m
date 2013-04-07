//
//  NPAppDelegate.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPAppDelegate.h"
#import "NPRTFDataToAttributedStringTransformer.h"

@implementation NPAppDelegate

#pragma mark app delegate methods

- (void)applicationWillFinishLaunching:(NSNotification *)aNotification
{
	
	// register Value Transformers
    [NSValueTransformer setValueTransformer:[[NPRTFDataToAttributedStringTransformer alloc] init]
                                    forName:@"NPRTFDataToAttributedStringTransformer"];
    
}

@end
