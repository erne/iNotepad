//
//  NSString+Additions.m
//  iNotepad
//
//  Created by Erne on 06-02-18.
//  Copyright © 2018 Ernesto Giannotta. All rights reserved.
//

#import "NSString+Additions.h"

@implementation NSString (additions)
-(BOOL)isValidEmail
{
    BOOL stricterFilter = NO; // Discussion http://blog.logichigh.com/2010/09/02/validating-an-e-mail-address/
    NSString *stricterFilterString = @"^[A-Z0-9a-z\\._%+-]+@([A-Za-z0-9-]+\\.)+[A-Za-z]{2,4}$";
    NSString *laxString = @"^.+@([A-Za-z0-9-]+\\.)+[A-Za-z]{2}[A-Za-z]*$";
    NSString *emailRegex = stricterFilter ? stricterFilterString : laxString;
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    return [emailTest evaluateWithObject:self];
}

- (NSString *_Nullable)fileTypeExtension;
{
    CFDictionaryRef declaration = UTTypeCopyDeclaration((__bridge CFStringRef _Nonnull)(self));
    CFDictionaryRef specification = CFDictionaryGetValue(declaration, kUTTypeTagSpecificationKey);
    CFArrayRef tagSpecifications = CFDictionaryGetValue(specification, kUTTypeTagSpecificationKey);
    CFStringRef ext = CFArrayGetValueAtIndex(tagSpecifications, 0);

    NSString *extension = (__bridge NSString *)ext;

    CFRelease(declaration);
    
    return extension;
}

@end
