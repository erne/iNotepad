//
//  NPStoreKitManager.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 26-07-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPStoreKitManager.h"
#import "RVNReceiptValidation.h"

@interface NPStoreKitManager ()

@property (readwrite) StoreKitStatus status;

@end

@implementation NPStoreKitManager

+ (instancetype)sharedInstance
{
    
    // single instance
    static NPStoreKitManager *sharedInstance = nil;
    
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    
    return sharedInstance;
    
}

+ (BOOL)canMakePurchases
{
 
    return [SKPaymentQueue canMakePayments];
    
}

+ (void)purchase{
    
    if ([self canMakePurchases]) {
        NPStoreKitManager *instance = [self sharedInstance];
        [instance checkAvailableProducts:instance];
    }
    
}

- (BOOL)purchased
{
    
    BOOL result = NO;
    
//#if DEBUG
//
//    return result;
//
//#endif
    
    NSDictionary *receiptInfo = RVNReceiptInfo();
    
#ifdef XSTORE_INAPP
    
    // check if original purchase was made of a version prior to 2.0
    NSString *originalApplicationVersion = receiptInfo[kRVNReceiptInfoKeyOriginalApplicationVersion];
    if ([originalApplicationVersion compare:@"2.0" options:NSNumericSearch] == NSOrderedAscending) {
        // old customer, return cool
        return YES;
        
    }
    
#endif
    
    //    NSLog(@"receiptInfo: %@", receiptInfo);
    
    NSArray *products = receiptInfo[kRVNReceiptInfoKeyInAppPurchaseReceipt];
    
    for (NSDictionary *product in products) {
        
        NSString *inAppProductID = product[kRVNReceiptInfoKeyInAppProductID];
        
        if ([inAppProductID isEqualToString:iNotepadActivation]) {
            result = YES;
            break;
        }

    }
    
    return result;
    
}

- (void)checkAvailableProducts:(id<NPStoreKitManagerRequestDelegate>)requestDelegate
{
    
    self.status = requesting;
    self.requestDelegate = requestDelegate;
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:iNotepadActivation]];
    request.delegate = self;
    [request start];
    
}

- (void)purchaseProduct:(SKProduct *)product withDelegate:(id<NPStoreKitManagerTransactionDelegate>)transactionDelegate;
{
    
    if (![self.class canMakePurchases]) {
        return;
    }
    
    if (!product) {
        return;
    }
    
    self.status = purchasing;
    self.transactionDelegate = transactionDelegate;
    SKMutablePayment *payment = [SKMutablePayment paymentWithProduct:product];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
    
}

- (void)restorePurchasesWithDelegate:(id<NPStoreKitManagerRequestDelegate>)requestDelegate
{
    
    self.status = requesting;
    self.requestDelegate = requestDelegate;
    SKReceiptRefreshRequest *request = [[SKReceiptRefreshRequest alloc] init];
    request.delegate = self;
    [request start];
    
}

#pragma mark - SKRequestDelegate

- (void)requestDidFinish:(SKRequest *)request
{
    [self.requestDelegate requestComplete:@{@"purchased": @([self purchased])}];
    // set status
    self.status = idle;
    // done with our delegate
    self.requestDelegate = nil;
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error
{
    if (!error) {
        // error is not guaranteed to be passed, weird given the name of the method
        // build our own
        NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: NSLocalizedString(@"Some error occurred", @"Some error occurred"),
                                          NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Apple Store does not respond.", @"Apple Store does not respond")};
        error = [NSError errorWithDomain:@"StoreKitManagerErrorDomain" code:0 userInfo:errorDictionary];
    }
    [self.requestDelegate requestComplete:@{@"error": error,
                                            @"request": request}];
    // set status
    self.status = idle;
    // done with our delegate
    self.requestDelegate = nil;
}

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response
{
    
    NSArray *invalidProducts = response.invalidProductIdentifiers;
    
    if ([invalidProducts containsObject:iNotepadActivation]) {
        NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: NSLocalizedString(@"Cannot find iNotepad activation product.", @"Cannot find iNotepad activation product"),
                                          NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Invalid purchase identifier.", @"Invalid purchase identifier")};
        NSError *error = [NSError errorWithDomain:@"StoreKitManagerErrorDomain" code:666 userInfo:errorDictionary];
        [self.requestDelegate requestComplete:@{@"error": error}];
    } else {
        [self.requestDelegate requestComplete:@{@"products": response.products}];
    }
    // set status
    self.status = idle;
     // done with our delegate
     self.requestDelegate = nil;
    
}


#pragma mark - SKPaymentTransactionObserver

- (BOOL)paymentQueue:(SKPaymentQueue *)queue
shouldAddStorePayment:(SKPayment *)payment
          forProduct:(SKProduct *)product
{
    return YES;
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions
{
    
    NSMutableSet *disposableProducts = [NSMutableSet set];
    
    for (SKPaymentTransaction *transaction in transactions) {
        
        // let delegate deal here with the transaction
        [self.transactionDelegate transactionUpdate:transaction];
        
        switch (transaction.transactionState) {
            case SKPaymentTransactionStatePurchasing:
                // something still to do, wait for the next one
                break;
                
            case SKPaymentTransactionStateDeferred:
                // something still to do, wait for the next one
                break;
 
            case SKPaymentTransactionStateFailed:
                // nothing to see here - finish
                [disposableProducts addObject:transaction.payment.productIdentifier];
                [queue finishTransaction:transaction];
                break;
                
           case SKPaymentTransactionStatePurchased:
                // success, tell it to the world
                [disposableProducts addObject:transaction.payment.productIdentifier];
                [[NSNotificationCenter defaultCenter] postNotificationName:kAppStoreStatusChangeNotification object:transaction];
                // finish
                [queue finishTransaction:transaction];
                break;

            case SKPaymentTransactionStateRestored:
                // success, tell it to the world
                [[NSNotificationCenter defaultCenter] postNotificationName:kAppStoreStatusChangeNotification object:transaction];
                [disposableProducts addObject:transaction.payment.productIdentifier];
                // finish
               [queue finishTransaction:transaction];
                break;
                
            default:
                // how to deal with this? will this thing hang around forever?
                break;
        }
    }
    
    // convolute hack to deal with multiple transaction hanging around, is it worth it?
    NSMutableSet *productIdentifiers = [NSMutableSet set];
    for (SKPaymentTransaction *transaction in queue.transactions) {
        [productIdentifiers addObject:transaction.payment.productIdentifier];
    }
    
    for (NSString *productIdentifier in disposableProducts) {
        [productIdentifiers removeObject:productIdentifier];
    }
    
    if (productIdentifiers.count == 0) {
        // set status
        self.status = idle;
        // done with our delegate
        self.transactionDelegate = nil;
    }
    
}

#pragma mark - NPStorekitManagerRequest delegate

- (void)requestComplete:(NSDictionary *)result
{
    
    NSError *error = result[@"error"];
    if (error) {
        // fail silently
        NSLog(@"request error: %@", error.localizedDescription);
        return;
    }
    
    NSNumber *purchased = result[@"purchased"];
    if (purchased) {
        // should have been handled via notification
        return;
    }
    
    NSArray *products = result[@"products"];
    if (products.count > 0) {
        // currently manage just 1 product
        SKProduct *product = products[0];
        [self purchaseProduct:product withDelegate:nil];
    }
    
}

@end
