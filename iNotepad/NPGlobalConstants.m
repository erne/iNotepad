//
//  NPGlobalConstants.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPGlobalConstants.h"

#define NSNotFoundRange ((NSRange){.location = (NSUInteger)NSNotFound, .length = 0UL})

@implementation NPGlobalConstants

// Notes handling
NSString * const kEmptyNoteName = @"…";
// Toolbar
NSString * const kHistoryToolIdentifier = @"com.apimac.notepad.navigationtool";

@end
