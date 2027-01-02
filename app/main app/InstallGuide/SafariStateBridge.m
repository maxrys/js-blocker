
#import "SafariStateBridge.h"

void GetSafariExtensionState(NSString *identifier, SafariStateCompletion completion) {
    [SFSafariExtensionManager
        getStateOfSafariExtensionWithIdentifier:identifier
        completionHandler:^(SFSafariExtensionState *state, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(state, error);
            });
        }
    ];
}
