//
//  NPGlobalConstants.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

#define NSNotFoundRange ((NSRange){.location = (NSUInteger)NSNotFound, .length = 0UL})

@interface NPGlobalConstants : NSObject

// Notes handling
extern NSString * const kEmptyNoteName;
// Toolbar
extern NSString * const kHistoryToolIdentifier;

+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error ;
+ (BOOL)indexValid:(NSInteger)index inArray:(NSArray *)array;

@end
