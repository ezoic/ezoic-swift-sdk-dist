//
// Ezoic Ads SDK
// Copyright © 2026 Ezoic Inc. All rights reserved.
//

// Google Mobile Ads instantiates mediation adapters by class name only, so
// nothing in an app references an adapter class and the linker would leave
// it out of the adapter's static archive unless the app passes -ObjC. This
// file holds the hard reference to Google's InMobi adapter. It is linked by
// every ads product; the SDK finds the adapter at runtime.
extern char ezoic_gad_mediation_adapter_inmobi __asm("_OBJC_CLASS_$_GADMediationAdapterInMobi");

const void *ezoic_inmobi_adapter_class(void) {
    return &ezoic_gad_mediation_adapter_inmobi;
}
