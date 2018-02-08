//
//  NPCategoryToken.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoryToken.h"
#import "NPCategory+Additions.h"

@implementation NPCategoryToken

- (id)initWithCategory:(NPCategory *)category
{
    
    self = [super init];

    if (self) {
        
        if (!category) {
            self = nil;
        }

        self.category = category;
        self.categoryName = category.categoryName;
        self.categoryURIRepresentation = category.objectID.URIRepresentation;

    }
    
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super init];
    
    if (self) {
        
        self.categoryName = [aDecoder decodeObjectForKey:@"categoryName"];
        self.categoryURIRepresentation = [aDecoder decodeObjectForKey:@"categoryURIRepresentation"];
        
    }
    
    return self;
    
}

- (BOOL)isEqual:(id)object
{
    
    if ([object isKindOfClass:[self class]]) {
        NPCategoryToken *token = object;
        return [self.categoryURIRepresentation isEqual:token.categoryURIRepresentation];
    }
    
    return NO;
    
}

- (void)encodeWithCoder:(NSCoder *)aCoder
{
    
    [aCoder encodeObject:self.categoryName forKey:@"categoryName"];
    [aCoder encodeObject:self.categoryURIRepresentation forKey:@"categoryURIRepresentation"];
    
}

@end
