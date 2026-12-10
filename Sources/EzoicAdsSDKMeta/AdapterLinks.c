//
// Ezoic Ads SDK
// Copyright © 2026 Ezoic Inc. All rights reserved.
//

// Google Mobile Ads instantiates mediation adapters by class name only, so
// nothing in an app references an adapter class and the linker would leave
// it out of the adapter's static archive unless the app passes -ObjC. This
// file holds the hard reference to Google's Meta Audience Network adapter.
// It is linked by the products that include Meta (EzoicAdsSDK,
// EzoicAdsSDKWithoutCMP); the SDK finds the adapter at runtime, so the
// NoMeta products link no Meta code at all.
extern char ezoic_gad_mediation_adapter_facebook __asm("_OBJC_CLASS_$_GADMediationAdapterFacebook");

const void *ezoic_meta_adapter_class(void) {
    return &ezoic_gad_mediation_adapter_facebook;
}
