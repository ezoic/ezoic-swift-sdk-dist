# FROZEN: this podspec is no longer released or kept in step with the SDK.
# CocoaPods trunk went read-only on December 2, 2026; the last EzoicAdsSDK on
# trunk is 1.19.1, and `s.version` below is not bumped by the release scripts
# (Distribution/release-from-artifact.sh in ezoic-swift-sdk leaves it alone).
# It also vendors only EzoicAdsSDKBinary, which since 1.24.0 can't link without
# EzoicConsentCoreBinary. Use Swift Package Manager (Package.swift); CocoaPods
# wrappers vendor the `-cocoapods` zips from the GitHub Releases directly.
Pod::Spec.new do |s|
  s.name             = 'EzoicAdsSDK'
  s.version          = '1.21.0'
  s.summary          = 'Ezoic Ads SDK for iOS (Prebid + Google Ad Manager).'
  s.description      = <<-DESC
    The official Ezoic Ads SDK for iOS. Closed-source binary distributed as an
    XCFramework. Mirrors the SwiftPM distribution at
    github.com/ezoic/ezoic-swift-sdk-dist. The vended framework module is
    `EzoicAdsSDKBinary`; import it from Swift as `import EzoicAdsSDKBinary`.
  DESC
  s.homepage         = 'https://github.com/ezoic/ezoic-swift-sdk-dist'
  s.license          = { :type => 'Proprietary', :text => 'Copyright (c) 2026 Ezoic Inc. All rights reserved. Governed by the Ezoic Terms of Service at https://www.ezoic.com/terms' }
  s.author           = { 'Ezoic Inc' => 'support@ezoic.com' }
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.9'

  # The xcframework is downloaded from the matching GitHub Release. The zip's
  # top-level entry is `EzoicAdsSDKBinary.xcframework` (see build-xcframework.sh
  # in the source repo).
  #
  # CocoaPods gets its own `-cocoapods` build of the same sources: the
  # PrebidMobile pod is built with BUILD_LIBRARY_FOR_DISTRIBUTION=YES while
  # SwiftPM builds Prebid without it, and since the static framework links the
  # host's Prebid it must be compiled against the matching ABI flavour. The
  # SwiftPM zip (no suffix) will not link under CocoaPods and vice versa.
  s.source = {
    :http => "https://github.com/ezoic/ezoic-swift-sdk-dist/releases/download/#{s.version}/EzoicAdsSDK-#{s.version}-cocoapods.xcframework.zip"
  }

  # The binary's .swiftinterface references these modules, so consumers need
  # them on the search path. CocoaPods pod names -> modules:
  #   PrebidMobile               -> PrebidMobile
  #   Google-Mobile-Ads-SDK      -> GoogleMobileAds
  #   AmazonPublisherServicesSDK -> DTBiOSSDK
  # Exact: the static XCFramework links the consumer's PrebidMobile (it no
  # longer embeds a private copy), and PrebidMobile's Swift ABI is not
  # library-evolution stable — must match the version the binary was built
  # against (source repo Package.resolved). Keep in step with Package.swift.
  #
  # `Core` is the SDK alone; `Meta` adds Google's Meta Audience Network
  # adapter (Meta through Google Ad Manager SDK Bidding). Both are installed
  # by default; apps that must not include Meta's SDK use
  # `pod 'EzoicAdsSDK/Core'`.
  s.default_subspecs = ['Core', 'Meta']

  s.subspec 'Core' do |core|
    core.vendored_frameworks = 'EzoicAdsSDKBinary.xcframework'
    core.dependency 'PrebidMobile', '3.4.1'
    core.dependency 'Google-Mobile-Ads-SDK', '~> 13.0'
    # Amazon APS (TAM). Exact 5.6.6, the version the binary is compiled against
    # (same as the SwiftPM amzn/swift-package-manager-amazon-aps pin).
    core.dependency 'AmazonPublisherServicesSDK', '5.6.6'
  end

  # Same adapter as the SwiftPM googleads-mobile-ios-mediation-meta 6.21.100
  # pin; it brings FBAudienceNetwork 6.21.1. Google Mobile Ads creates the
  # adapter by class name; CocoaPods links the app with -ObjC, which loads it.
  s.subspec 'Meta' do |meta|
    meta.dependency 'EzoicAdsSDK/Core'
    meta.dependency 'GoogleMobileAdsMediationFacebook', '6.21.1.0'
  end
end
