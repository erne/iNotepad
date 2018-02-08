//
//  NPCategoryToken.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@class NPCategory;

/*!
 An object that can represent a category to be used as a tag token and can be coded.
 */
@interface NPCategoryToken : NSObject <NSCoding>

/*!
 Convenience initializer to set up the token representing the passed category.
 */
- (id)initWithCategory:(NPCategory *)category;

@property (strong, nonatomic) NPCategory *category;

/*!
 The name of the represented category to be displayed as a tag token.
 */
@property (strong, nonatomic) NSString *categoryName;

/*!
 URI allowing the creation of the represented Category object.
 */
@property (strong, nonatomic) NSURL *categoryURIRepresentation;

@end
