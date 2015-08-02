//
//  NPStoreKitManager.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 26-07-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPStoreKitManager.h"
#import "RVNReceiptValidation.h"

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

+ (void)purchase{
    
    NPStoreKitManager *instance = [self sharedInstance];
    [instance checkAvailableProducts:instance];
    
}

- (BOOL)purchased
{
    
    BOOL result = NO;
    
#if DEBUG
    
    return result;
    
#endif
    
    NSDictionary *receiptInfo = RVNReceiptInfo();
    
    //    NSLog(@"receiptInfo: %@", receiptInfo);
    
    NSArray *products = receiptInfo[kRVNReceiptInfoKeyInAppPurchaseReceipt];
    
    for (NSDictionary *product in products) {
        
        NSString *inAppProductID = product[kRVNReceiptInfoKeyInAppProductID];
        
        result = [inAppProductID isEqualToString:iNotepadActivation];
        
    }
    
    return result;
    
}

- (void)checkAvailableProducts:(id<NPStoreKitManagerRequestDelegate>)requestDelegate
{
    
    self.requestDelegate = requestDelegate;
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:iNotepadActivation]];
    request.delegate = self;
    [request start];
    
}

- (void)purchaseProduct:(SKProduct *)product withDelegate:(id<NPStoreKitManagerTransactionDelegate>)transactionDelegate;
{
    
    if (!product) {
        return;
    }
    
    self.transactionDelegate = transactionDelegate;
    SKMutablePayment *payment = [SKMutablePayment paymentWithProduct:product];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
    
}

- (void)restorePurchasesWithDelegate:(id<NPStoreKitManagerRequestDelegate>)requestDelegate
{
    
    self.requestDelegate = requestDelegate;
    SKReceiptRefreshRequest *request = [[SKReceiptRefreshRequest alloc] init];
    request.delegate = self;
    [request start];
    
}

#pragma mark - SKRequestDelegate

- (void)requestDidFinish:(SKRequest *)request
{
    [self.requestDelegate requestComplete:@{@"purchased": @([self purchased])}];
    // done with our delegate
    self.requestDelegate = nil;
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error
{
    if (!error) {
        // error is not guaranteed to be passed, weird given the name of the method
        // buil our own
        NSDictionary *errorDictionary = @{NSLocalizedDescriptionKey: NSLocalizedString(@"Cannot find iNotepad activation product.", @"Cannot find iNotepad activation product"),
                                          NSLocalizedFailureReasonErrorKey: NSLocalizedString(@"Apple Store does not respond.", @"Apple Store does not respond")};
        error = [NSError errorWithDomain:@"StoreKitManagerErrorDomain" code:0 userInfo:errorDictionary];
    }
    [self.requestDelegate requestComplete:@{@"error": error,
                                            @"request": request}];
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
     // done with our delegate
     self.requestDelegate = nil;
    
}


#pragma mark - SKPaymentTransactionObserver

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions
{
    
    for (SKPaymentTransaction *transaction in transactions) {
        
        [self.transactionDelegate transactionUpdate:transaction];
        
        switch (transaction.transactionState) {
            case SKPaymentTransactionStateFailed:
                [queue finishTransaction:transaction];
                break;
 
            case SKPaymentTransactionStatePurchased:
                [[NSNotificationCenter defaultCenter] postNotificationName:kAppStoreStatusChangeNotification object:transaction];
                [queue finishTransaction:transaction];
                break;

            case SKPaymentTransactionStateRestored:
                [[NSNotificationCenter defaultCenter] postNotificationName:kAppStoreStatusChangeNotification object:transaction];
               [queue finishTransaction:transaction];
                break;
                
            default:
                break;
        }
    }
    
    if (queue.transactions.count == 0) {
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
