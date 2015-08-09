//
//  SKProduct+Additions.m
//  iNotepad
//
//  Created by Erne on 06-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "SKProduct+Additions.h"

@implementation SKProduct (Additions)

- (NSString *)localizedPrice
{
    
    NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc] init];
    numberFormatter.formatterBehavior = NSNumberFormatterBehavior10_4;
    numberFormatter.numberStyle = NSNumberFormatterCurrencyStyle;
    numberFormatter.minimumFractionDigits = 2;
    numberFormatter.maximumFractionDigits = 2;
    numberFormatter.locale = self.priceLocale;
    
    return [numberFormatter stringFromNumber:self.price];
    
}

@end
