
#import <SafariServices/SafariServices.h>

typedef void (^SafariStateCompletion)(
    SFSafariExtensionState * _Nullable state,
    NSError * _Nullable error
);

void GetSafariExtensionState(
    NSString * _Nonnull identifier,
    SafariStateCompletion _Nonnull completion
);
