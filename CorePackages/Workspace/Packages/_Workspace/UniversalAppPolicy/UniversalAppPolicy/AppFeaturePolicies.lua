local UserInputService = game:GetService("UserInputService")
local parent = script.Parent
local parent2 = parent.Parent

local IsVRAppBuild = require(parent2.AppCommonLib).IsVRAppBuild
local isTenFootInterface = require(parent2.AppCommonLib).isTenFootInterface

local Cryo = require(parent2.Cryo)
local Foundation = require(parent2.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local values = Cryo.Dictionary.values(ColorMode)
local CrossPlayCapabilities = require(script.Parent.Enum.CrossPlayCapabilities)

local SharedFlags = require(parent2.SharedFlags)
local FFlagSduiConditionalPropsAppPolicyCondition = SharedFlags.FFlagSduiConditionalPropsAppPolicyCondition
local FFlagAXPersonalizedRecommendationsMenu = SharedFlags.FFlagAXPersonalizedRecommendationsMenu
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies
local isRunningInStudio = require(parent2.AppCommonLib).isRunningInStudio
local GetFFlagDisableCDLQrCodeForMaquettes = SharedFlags.GetFFlagDisableCDLQrCodeForMaquettes
local GetFFlagUseEnablePremiumUserFeaturesAppPolicy = SharedFlags.GetFFlagUseEnablePremiumUserFeaturesAppPolicy
local GetFFlagLuafiedReportEntryPoints = SharedFlags.GetFFlagLuafiedReportEntryPoints
local GetFFlagEnableAbuseReport10ft = SharedFlags.GetFFlagEnableAbuseReport10ft
local GetFFlagUseExternalBrowserForAgeGuidelines10ft = SharedFlags.GetFFlagUseExternalBrowserForAgeGuidelines10ft
local GetFFlagEnableGateNotificationPreferencesTab = SharedFlags.GetFFlagEnableGateNotificationPreferencesTab
local GetFFlagEnableSupportCenter = SharedFlags.GetFFlagEnableSupportCenter
local FFlagLuaAppHomeVngAppUpsell = SharedFlags.FFlagLuaAppHomeVngAppUpsell
local FFlagVngAppUpsellPcLayout = SharedFlags.FFlagVngAppUpsellPcLayout
local FFlagLuaAppParentUpsellPolicy = SharedFlags.FFlagLuaAppParentUpsellPolicy
local FFlagRenameParentEmailForVerificationUpsell = SharedFlags.FFlagRenameParentEmailForVerificationUpsell
local GetFFlagSeamlessVoiceConsentToastPolicy = SharedFlags.GetFFlagSeamlessVoiceConsentToastPolicy
local GetFFlagEnableMultiPageSignup = SharedFlags.GetFFlagEnableMultiPageSignup

local GetFIntExclusiveFallbackExclusiveUnderageCutoffForMultiPageSignup = SharedFlags.GetFIntExclusiveFallbackExclusiveUnderageCutoffForMultiPageSignup
local FFlagEnableMicrosoftStorePaymentsPlatform = SharedFlags.FFlagEnableMicrosoftStorePaymentsPlatform
local FFlagEnableMilkyWayPaymentsPlatformV2 = SharedFlags.FFlagEnableMilkyWayPaymentsPlatformV2
local FFlagAppIaScrollAwayGuac = SharedFlags.FFlagAppIaScrollAwayGuac
local FFlagEnableScreentimeMoreTimeOption = SharedFlags.FFlagEnableScreentimeMoreTimeOption
local FFlagEnableFriendsRenamingForAll = SharedFlags.FFlagEnableFriendsRenamingForAll
local FFlagGuacCanRenderTransferOnProfile = SharedFlags.FFlagGuacCanRenderTransferOnProfile
local FFlagEnableRadar = SharedFlags.FFlagEnableRadar
local FFlagEnableFaceIDTextOnAddAuthMethodPage = SharedFlags.FFlagEnableFaceIDTextOnAddAuthMethodPage
local FFlagEnableMorePageExitButtonSupport = SharedFlags.FFlagEnableMorePageExitButtonSupport
local FFlagEnableMorePageDirectionalLayoutRolloutFix = SharedFlags.FFlagEnableMorePageDirectionalLayoutRolloutFix
local FFlagAEGIS2UseGuacToShowEnabledMessage = SharedFlags.FFlagAEGIS2UseGuacToShowEnabledMessage
local FFlagAEGIS2UseGuacToShowFAEUpsell = SharedFlags.FFlagAEGIS2UseGuacToShowFAEUpsell
local fFlagMacMenuBarContentUpdates = SharedFlags.GetFFlagMacMenuBarContentUpdates()

local defineFastFlag = game:DefineFastFlag("LuaAppEnableRecommendedCarouselForDesktop", false)
local defineFastFlag2 = game:DefineFastFlag("DisableWebViewSupportInStudio", false)
local FFlagUsesCancelSearchAppPolicy = SharedFlags.FFlagUsesCancelSearchAppPolicy
local defineFastFlag3 = game:DefineFastFlag("DebugUseLegacyCrossPlayApi", false)
local defineFastString = game:DefineFastString("DebugOverrideCrossPlaySettingsKey", "")
local defineFastString2 = game:DefineFastString("DebugOverrideCrossPlayQueryParam", "")
local defineFastFlag4 = game:DefineFastFlag("DebugCrossPlaySystemUi", false)
local defineFastString3 = game:DefineFastString("DebugOverrideCrossPlayUri", "")
local text = game:DefineFastString("DebugMomentsFeatureList", "")
local defineFastFlag5 = game:DefineFastFlag("GuacAppPolicyDisableSignupCheckbox", false)
local defineFastFlag6 = game:DefineFastFlag("FlyoutDisablePremiumEntrypoint1", false)
local defineFastFlag7 = game:DefineFastFlag("GuacDisableBlackbirdEntrypoints", false)

local showIllegalContentReportingUI = game:DefineFastFlag("DebugForceShowIllegalContentReportingUI", false)
local FFlagExpChatUseGuacForFOMOUpsell = SharedFlags.FFlagExpChatUseGuacForFOMOUpsell
local FFlagExpChatUseGuacForCrossAgeChat = SharedFlags.FFlagExpChatUseGuacForCrossAgeChat
local FFlagEnableAndroidTvAppPolicies = SharedFlags.FFlagEnableAndroidTvAppPolicies
local FFlagEnableCoreContentAccountType = SharedFlags.FFlagEnableCoreContentAccountType
local FFlagEnableFlyoutUncheckedBadge = SharedFlags.FFlagEnableFlyoutUncheckedBadge
local FFlagEnableNonFlyoutUncheckedBadge = SharedFlags.FFlagEnableNonFlyoutUncheckedBadge
local FFlagLuaAppSupportDisablePlayableWhenLoading = SharedFlags.FFlagLuaAppSupportDisablePlayableWhenLoading
local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab
local FFlagAppChatOnConsoles = SharedFlags.FFlagAppChatOnConsoles
local defineFastFlag8 = game:DefineFastFlag("UseOriginalPlatformChatPolicy", false)
local FFlagFriendsChatEnableConversationConsent = SharedFlags.FFlagFriendsChatEnableConversationConsent
local FFlagFriendsChatDiscloseUpdateSecondVersion = SharedFlags.FFlagFriendsChatDiscloseUpdateSecondVersion
local FFlagFriendsChatHasFriendsGate = SharedFlags.FFlagFriendsChatHasFriendsGate
local FFlagAddPinExperienceTargetDestinationGUACPolicy = SharedFlags.FFlagAddPinExperienceTargetDestinationGUACPolicy
local FFlagFriendsChatSuggestedUsers = SharedFlags.FFlagFriendsChatSuggestedUsers

game:DefineFastFlag("BehaviorCollectionControlEnabled", false)

game:DefineFastFlag("LuaAppPromotionalEmailsCheckboxEnabledInAppPolicy", false)

local GetFFlagNotificationsComplianceShouldRestrictStream = SharedFlags.GetFFlagNotificationsComplianceShouldRestrictStream

local function AppFeaturePolicies(options)
	local function getVRDefaultPolicy(key, p) -- 9 equivalent calls inferred from this helper
		if options[key] ~= nil then
			return options[key]
		elseif IsVRAppBuild() then
			return p
		end

		return not p
	end

	return {
		getFriendFinder = function()
			return options.FriendFinder or false
		end,
		getGameDetailsMorePage = function()
			return options.GameDetailsMorePage or false
		end,
		getGameDetailsSubtitle = function()
			return options.GameDetailsSubtitle or false
		end,
		getShowGlobalCounters = function()
			return options.GameDetailsShowGlobalCounters or false
		end,
		getGameDetailsPlayWithFriends = function()
			return options.GameDetailsPlayWithFriends or false
		end,
		getGameInfoList = function()
			return options.GameInfoList or false
		end,
		getGamePlaysAndRatings = function()
			return options.GamePlaysAndRatings or false
		end,
		getNotifications = function()
			return options.Notifications or false
		end,
		getRecommendedGames = function()
			if defineFastFlag then
				return options.RecommendedGames or false
			end
			if isSubjectToDesktopPolicies() then
				return false
			end
			return options.RecommendedGames or false
		end,

		getSearchBar = function()
			return options.SearchBar or false
		end,
		getMorePageContent = function()
			if defineFastFlag8 then
				return options.MorePageContent
			end
			if FFlagAppChatOnConsoles then
				return options.MorePageContent2
			end
			return options.MorePageContent
		end,
		getAboutPageType = function()
			return options.AboutPageType or "CJVAbout"
		end,
		getSettingsPageType = function()
			return options.SettingsPageType or "Settings"
		end,
		getSocialLinks = function()
			return options.SocialLinks or false
		end,
		getSocialGroupLinks = function()
			return options.SocialGroupLinks or false
		end,
		getCommunityLinksEnabled = function()
			return options.CommunityLinksEnabled or false
		end,
		getGameInfoShowBadges = function()
			return options.GameInfoShowBadges or false
		end,
		getGameInfoShowCreated = function()
			return options.GameInfoShowCreated or false
		end,
		getGameInfoShowGamepasses = function()
			return options.GameInfoShowGamepasses or false
		end,
		getGameInfoShowGenre = function()
			return options.GameInfoShowGenre or false
		end,
		getGameInfoShowSubgenre = function()
			return options.GameInfoShowSubgenre or false
		end,
		getGameInfoShowMaxPlayers = function()
			return options.GameInfoShowMaxPlayers or false
		end,
		getGameInfoShowServers = function()
			return options.GameInfoShowServers or false
		end,
		getGameInfoShowUpdated = function()
			return options.GameInfoShowUpdated or false
		end,
		getGameInfoShowAgeRecommendation = function()
			if options.GameInfoShowAgeRecommendation == nil then
				return true
			end
			return options.GameInfoShowAgeRecommendation
		end,
		getGameInfoShowVoiceAndChatFeatures = function()
			if options.GameInfoShowVoiceAndChatFeatures == nil then
				return true
			end
			return options.GameInfoShowVoiceAndChatFeatures
		end,
		getSiteMessageBanner = function()
			return options.SiteMessageBanner or false
		end,
		getAlertRateLimit = function()
			return options.AlertRateLimit or 300
		end,
		getSearchAutoComplete = function()
			return options.SearchAutoComplete or false
		end,
		getShowStudioCTA = function()
			return options.ShowStudioCTA or false
		end,
		getAppIaScrollAwayEnabled = if FFlagAppIaScrollAwayGuac
			then function()
				return options.AppIaScrollAwayEnabled or false
			end
			else nil,

		getUseOmniRecommendation = function()
			if options.UseOmniRecommendation == nil then
				return true
			end
			return options.UseOmniRecommendation
		end,

		getUseWidthBasedFormFactorRule = function()
			return options.UseWidthBasedFormFactorRule or false
		end,
		getShowYouTubeAgeAlert = function()
			if options.ShowYouTubeAgeAlert == nil then
				return true
			end
			return options.ShowYouTubeAgeAlert
		end,
		getShowVideoThumbnails = function()
			return options.ShowVideoThumbnails or false
		end,
		getHomeIcon = function()
			return options.HomeIcon or "LuaApp/icons/ic-roblox-close"
		end,
		getGameInfoListShowRNVDeveloper = function()
			return options.GameInfoListShowRNVDeveloper or false
		end,
		getGameInfoListDeveloper = function()
			return options.GameInfoListDeveloper or false
		end,
		getShowDisplayName = function()
			if options.ShowDisplayName == nil then
				return true
			end
			return options.ShowDisplayName
		end,
		getShowAlias = function()
			if options.ShowUserAlias == nil then
				return true
			end
			return options.ShowUserAlias
		end,
		getCatalogReportingDisabled = function()
			return options.CatalogReportingDisabled or false
		end,
		getGameReportingDisabled = function()
			return options.GameReportingDisabled or false
		end,
		getGamesPageCreationCenterTitle = function()
			return options.GamesPageCreationCenterTitle or false
		end,
		shouldUseExternalBrowserForDisclaimerLinks = function()
			return options.UseExternalBrowserForDisclaimerLinks or false
		end,
		shouldUseExternalBrowserForMorePageItem = function()
			return options.UseExternalBrowserForMoreLinks or false
		end,
		getCatalogShow3dView = function()
			return options.CatalogShow3dView or false
		end,
		getItemDetailsFullView = function()
			return options.ItemDetailsFullView or false
		end,
		getCatalogCommunityCreations = function()
			return options.CatalogCommunityCreations or false
		end,
		getCatalogPremiumCategory = function()
			return options.CatalogPremiumCategory or false
		end,
		getShowCatalogPremiumContent = function()
			return options.CatalogPremiumContent or false
		end,
		getRobloxCreatedItemsCreatedByLuobu = function()
			if options.RobloxCreatedItemsCreatedByLuobu == nil then
				return true
			end
			return options.RobloxCreatedItemsCreatedByLuobu
		end,
		getHomePageFriendSection = function()
			return options.HomePageFriendSection or false
		end,
		getHomePageProfileLink = function()
			return options.HomePageProfileLink or false
		end,
		getPurchasePromptIncludingWarning = function()
			if options.PurchasePromptIncludingWarning == nil then
				return true
			end
			return options.PurchasePromptIncludingWarning
		end,
		getCheckUserAgreementsUpdatedOnLogin = function()
			if options.CheckUserAgreementsUpdatedOnLogin == nil then
				return true
			end
			return options.CheckUserAgreementsUpdatedOnLogin
		end,
		getAddUserAgreementIdsToSignupRequest = function()
			return options.AddUserAgreementIdsToSignupRequest or false
		end,
		RequireExplicitVoiceConsent = function()
			return options.RequireExplicitVoiceConsent or false
		end,
		getRequireExplicitAvatarVideoConsent = function()
			return options.RequireExplicitAvatarVideoConsent or false
		end,
		getShowVoiceUpsellV2 = function()
			return options.ShowVoiceUpsellV2 or false
		end,
		getShouldShowGroupsTile = function()
			return options.ShouldShowGroupsTile or false
		end,
		useLuobuAuthentication = function()
			return options.UseLuobuAuthentication or false
		end,
		useWechatQQAuthentication = function()
			return options.UseWechatQQAuthentication or false
		end,
		useMSDKWebAuthentication = function()
			return options.UseMSDKWebAuthentication or false
		end,
		getQrFriendingEnabled = function()
			return options.QrFriendingEnabled or false
		end,
		getShouldShowCameraPermissionInAgreementsPrompt = function()
			return options.ShouldShowCameraPermissionInAgreementsPrompt or false
		end,
		getExperienceInviteShareLinkEnabled = function()
			return options.ExperienceInviteShareLinkEnabled or false
		end,
		getCsatSurveyRestrictTextInput = function()
			return options.CsatSurveyRestrictTextInput or false
		end,
		useGridPageLayout = function()
			if IsVRAppBuild() then
				return getVRDefaultPolicy("UseGridPageLayout", true) -- inferred equivalent call
			elseif options.UseGridPageLayout == nil then
				return isSubjectToDesktopPolicies()
			end
			return options.UseGridPageLayout
		end,

		usePhoneSearchDiscoverEntry = function()
			if options.UsePhoneSearchDiscoverEntry == nil then
				return not isSubjectToDesktopPolicies()
			end
			return options.UsePhoneSearchDiscoverEntry
		end,

		getShouldSystemBarUsuallyBePresent = function()
			if IsVRAppBuild() then
				return getVRDefaultPolicy("ShouldSystemBarUsuallyBePresentForVR", true) -- inferred equivalent call
			elseif isTenFootInterface() then
				return true
			end
			return options.ShouldSystemBarUsuallyBePresent or false
		end,

		getContactImporterEnabled = function()
			if isSubjectToDesktopPolicies() then
				return false
			end
			return options.ContactImporterEnabled or false
		end,

		getShouldShowSettingsPermissionsAdditionalInstructions = function()
			return options.shouldShowSettingsPermissionsAdditionalInstructions or false
		end,
		getUseVRFTUXPanel = function()
			return getVRDefaultPolicy("UseVRFTUXPanel", true) -- inferred equivalent call
		end,

		getWebViewSupport = function()
			if isRunningInStudio() then
				return not defineFastFlag2
			end

			return getVRDefaultPolicy("EnableWebViewSupport", false) -- inferred equivalent call
		end,

		getUseLuafiedReportFlow = function()
			if IsVRAppBuild() and GetFFlagLuafiedReportEntryPoints() then
				return getVRDefaultPolicy("UseLuafiedReportFlow", true) -- inferred equivalent call
			elseif GetFFlagEnableAbuseReport10ft() then
				return options.UseLuafiedReportFlow or false
			end

			return nil
		end,
		getThrottleFramerate = function()
			return getVRDefaultPolicy("ThrottleFramerate", false) -- inferred equivalent call
		end,

		getUseRoundedCorners = function()
			if IsVRAppBuild() then
				return getVRDefaultPolicy("UseRoundedCorners", true) -- inferred equivalent call
			end

			return false
		end,
		getGameInfoShowChatFeatures = function(): boolean
			return false
		end,
		getDisplayCheckboxInVoiceConsent = function()
			if GetFFlagSeamlessVoiceConsentToastPolicy() then
				return options.DisplayCheckboxInVoiceConsent or false
			end
			return false
		end,
		getExperienceChatAvailability = function()
			return options.ExperienceChatAvailability or "unknown"
		end,
		getInCommsRegionBubble = function()
			if FFlagAEGIS2UseGuacToShowEnabledMessage then
				return options.InCommsRegionBubble or false
			end
			return false
		end,
		getShowInExpFAEUpsell = function()
			if FFlagAEGIS2UseGuacToShowFAEUpsell then
				return options.ShowInExpFAEUpsell or false
			end
			return false
		end,

		getUseAmpV2WizardForVpc = function()
			return options.UseAmpV2WizardForVpc or false
		end,

		getAmpV2VpcExcludedRequestTypes = function()
			return options.AmpV2VpcExcludedRequestTypes or {}
		end,
		getShowFOMOUpsell = function()
			if FFlagExpChatUseGuacForFOMOUpsell then
				return options.ShowFOMOUpsell or false
			end
			return false
		end,

		getShowCrossAgeChat = function()
			if FFlagExpChatUseGuacForCrossAgeChat then
				return options.ShowCrossAgeExpChat or false
			end
			return false
		end,

		getCanSeeChatTerminology = function()
			return options.canSeeChatTerminology or false
		end,

		getPartyChatReactionsEligible = function(): boolean
			return options.PartyChatReactionsEligible == true
		end,
		getAllowCameraMovements = function()
			return getVRDefaultPolicy("AllowCameraMovements", false) -- inferred equivalent call
		end,

		getShouldSkipAvatarLandingPage = function()
			return getVRDefaultPolicy("ShouldSkipAvatarLandingPage", true) -- inferred equivalent call
		end,

		getShowPassesOnExperienceDetails = function()
			return options.ShowPassesOnExperienceDetails or false
		end,
		getDisableCDLQrCodeForMaquettes = function()
			if GetFFlagDisableCDLQrCodeForMaquettes() then
				return options.DisableCDLQrCodeForMaquettes
			end
			return false
		end,

		getDisableIAPEntryPoint = function()
			return options.DisableIAPEntryPoint or false
		end,
		getEnforceAgeRestrictedLogin = function()
			return options.EnforceAgeRestrictedLogin or false
		end,
		getUrlAuthRoutes = function()
			local routes = options.Routes or {}

			if routes then
				return routes.auth or {}
			end
			return {}
		end,

		getShowDisconnectButton = function()
			return options.ShowDisconnectButton or false
		end,
		getUseSingleSignOn = function()
			if isRunningInStudio() then
				return false
			end
			return options.UseSingleSignOn or false
		end,
		getGridCarouselSeeAllTilesEnabled = function()
			return options.UseGridCarouselSeeAllTiles or false
		end,
		getSearchWithoutNavigatingEnabled = function()
			if isTenFootInterface() then
				return false
			end
			return options.SingleSearchPageNoNavigation or false
		end,
		getGameListCategoryScrollListEnabled = function()
			return options.GetGamesListCategoryTabs or false
		end,
		getForceTheme = function()
			local mapped = Cryo.List.map(values, function(value)
				return value:lower()
			end)
			if options.ForceTheme and Cryo.List.find(mapped, options.ForceTheme:lower()) then
				return options.ForceTheme
			end

			return nil
		end,
		enableExperienceDetailsPanel = function()
			return options.EnableExperienceDetailsPanel or false
		end,
		getDisableRegularLogin = function(): boolean
			return not options.EnableWebViewSupport and not options.EnableRegularLoginWithoutWebViewSupport
		end,
		getAllowPlatformAccountSwitching = function()
			return options.AllowPlatformAccountSwitching or false
		end,
		useLegacyCrossPlayApi = function()
			return defineFastFlag3 or options.useLegacyCrossPlayApi or false
		end,
		useCrossPlaySystemUi = function()
			return defineFastFlag4 or options.useCrossPlaySystemUi or false
		end,
		getCrossPlayUri = function()
			if defineFastString3 ~= "" then
				return defineFastString3
			end

			return options.crossPlayUri or ""
		end,
		getCrossPlayCapabilities = function()
			return Cryo.List.foldLeft(options.crossPlayCapabilities or {}, function(p, key)
				if Cryo.List.find(p, key) then
					return p
				end
				return Cryo.List.join(p, { CrossPlayCapabilities[key] })
			end, {})
		end,

		getCrossPlaySettingsKey = function()
			if defineFastString ~= "" then
				return defineFastString
			end

			return options.crossPlaySettingsKey or ""
		end,
		getCrossPlayQueryParam = function()
			if defineFastString2 ~= "" then
				return defineFastString2
			end

			return options.crossPlayQueryParam or ""
		end,
		getPromotionalEmailsCheckboxEnabled = function()
			if game:GetFastFlag("LuaAppPromotionalEmailsCheckboxEnabledInAppPolicy") then
				return options.PromotionalEmailsCheckboxEnabled or false
			end
			return false
		end,

		getPromotionalEmailsOptInByDefault = function()
			if game:GetFastFlag("LuaAppPromotionalEmailsCheckboxEnabledInAppPolicy") then
				return options.PromotionalEmailsOptInByDefault or false
			end
			return false
		end,

		getSupportsOverscan = function()
			return options.SupportsOverscan or false
		end,
		getUseConsoleGameJoinCard = function()
			return options.UseConsoleGameJoinCard or false
		end,
		getPlatformDisplayName = function()
			return options.platformDisplayName or ""
		end,
		getPlatformAccountName = function()
			return options.platformAccountName or nil
		end,
		getSupportsProfileSwitching = function()
			return options.supportsProfileSwitching or false
		end,
		getMountAllOmniFeedItems = function()
			return options.mountAllOmniFeedItems or false
		end,
		getFriendCodeQrCodeScannerEnabled = function()
			return options.FriendCodeQrCodeScannerEnabled or false
		end,
		getInviteFriendsDisabled = function()
			return options.InviteFriendsDisabled or false
		end,
		getRealNamesInDisplayNamesEnabled = function()
			return options.RealNamesInDisplayNamesEnabled or false
		end,
		getProfileShareLinkEnabled = function()
			return options.ProfileShareLinkEnabled
		end,
		getProfileCopyLinkEnabled = function()
			return options.ProfileCopyLinkEnabled
		end,
		getEnablePremiumUserFeatures = function()
			if GetFFlagUseEnablePremiumUserFeaturesAppPolicy() then
				return options.EnablePremiumUserFeatures or false
			end
			return nil
		end,
		getEnableDualLogin = function()
			return options.enableDualLogin or false
		end,

		getUseExternalBrowserForAgeGuidelines = function()
			if GetFFlagUseExternalBrowserForAgeGuidelines10ft() then
				return options.UseExternalBrowserForAgeGuidelines or false
			end
			return nil
		end,

		getEnableHomePageAgeBlock = function()
			return options.EnableHomePageAgeBlock or false
		end,
		getEnableUAppAccessBlock = function()
			return options.EnableUAppAccessBlock or false
		end,
		getUAppBlockPageTextMapKey = function()
			return options.UAppBlockPageTextMapKey or nil
		end,
		getUAppBlockPageShouldDisableLogOut = function()
			return options.UAppBlockPageShouldDisableLogOut or nil
		end,
		getContactsToastEnabled = function()
			return options.ContactsToastEnabled or false
		end,
		getEnableProfileQrCode = function()
			return options.EnableProfileQrCode or false
		end,
		getEnableRadar = if FFlagEnableRadar
			then function()
				return options.EnableRadar or false
			end
			else nil,

		getCanRenderTransferOnProfile = function()
			if FFlagGuacCanRenderTransferOnProfile then
				return options.CanRenderTransferOnProfile or false
			end
			return false
		end,
		getShowVNGLoginWithExistingAccountQuickLoginButton = function()
			return options.ShowVNGLoginWithExistingAccountQuickLoginButton or false
		end,
		getUseCrossDeviceLoginByDefault = function()
			return options.UseCrossDeviceLoginByDefault or false
		end,
		getShowVNGAge12Badge = function()
			return options.ShowVNGAge12Badge or false
		end,
		getShowBrazilContentRatingLogo = function()
			return options.ShowBrazilContentRatingLogo or false
		end,
		getUseVNGUserAgreementPopup = function()
			return options.UseVNGUserAgreementPopup or false
		end,
		getRedirectBuyRobuxToVNG = function()
			return options.RedirectBuyRobuxToVNG or false
		end,
		getShowVNGTosForRobuxUpsell = function()
			return options.ShowVNGTosForRobuxUpsell or false
		end,
		getBlockVNGU12SignUpOnClientSide = function()
			return options.BlockVNGU12SignUpOnClientSide or false
		end,

		getMetaSignupMinimumAge = function(): number?
			if not IsVRAppBuild() then
				return nil
			end
			return tonumber(options.MetaSignupMinimumAge) or 10
		end,
		getUseAgeInput = function()
			return options.UseAgeInput or false
		end,
		getLoginUsernameOnly = function()
			return options.LoginUsernameOnly or false
		end,
		getDisableEmailOTPLogin = function()
			return options.DisableEmailOTPLogin or false
		end,
		getDisableLoginForgotButton = function()
			return options.DisableLoginForgotButton or false
		end,
		getDisableLogOutEmailUpsell = function()
			return options.DisableLogOutEmailUpsell or false
		end,
		getVerifiedSignupCountry = function()
			return options.verifiedSignupCountry or false
		end,

		getParentalConsentAgreementId = function()
			return options.parentalConsentAgreementId or ""
		end,

		getIsStrictComplianceEnabled = function()
			return options.isStrictComplianceEnabled or false
		end,

		getUseKoreaKISAUserAgreementPopup = function()
			return options.useKoreaKISAUserAgreementPopup or false
		end,

		getEnableNotificationPreferencesPage = function()
			if GetFFlagEnableGateNotificationPreferencesTab() then
				return options.EnableNotificationPreferencesPage or false
			end
			return nil
		end,

		getVNGFormRequired = function()
			return options.VNGFormRequired or false
		end,
		getUpsellVoiceForPhoneVerification = function()
			return options.UpsellVoiceForPhoneVerification or false
		end,
		getIsLinkedVRModeAvailable = function(): boolean
			local platform = UserInputService:GetPlatform()
			return platform == Enum.Platform.Windows or platform == Enum.Platform.UWP
		end,
		getShouldShowPhoneUpsell = function()
			return options.ShouldShowPhoneUpsell or false
		end,
		getTermsOfUseLink = function()
			return options.TermsOfUseLink or ""
		end,
		getPrivacyPolicyLink = function()
			return options.PrivacyPolicyLink or ""
		end,
		getVngAppUpsell = function()
			if FFlagLuaAppHomeVngAppUpsell then
				return options.VngAppUpsell or false
			end
			return false
		end,

		getVngAppUpsellPcLayout = if FFlagVngAppUpsellPcLayout
			then function()
				return options.VngAppUpsellPcLayout or false
			end
			else nil,

		getShouldHideContactImporterUpsell = function()
			return options.ShouldHideContactImporterUpsell or false
		end,
		getContactImporterEncouraged = function()
			return options.contactImporterEncouraged or false
		end,
		getFriendRequestNicknamesEnabled = function(): boolean
			return false
		end,
		getShouldShowVpcPlayButtonUpsells = if FFlagLuaAppParentUpsellPolicy
			then function()
				return options.shouldShowVpcPlayButtonUpsells or false
			end
			else nil,

		getDisablePlayableWhenLoading = if FFlagLuaAppSupportDisablePlayableWhenLoading
			then function()
				return options.DisablePlayableWhenLoading or false
			end
			else nil,

		getRenamePaymentsToSpendingTab = function()
			return options.renamePaymentsToSpendingTab or false
		end,

		getNotificationsCanReceiveStream = function()
			if GetFFlagNotificationsComplianceShouldRestrictStream() then
				return options.notificationsCanAccessStream or false
			end
			return nil
		end,

		getNotificationsCanReceivePush = function()
			return options.notificationsCanAccessPush or false
		end,
		getPushNotificationsUpsell = function()
			return options.ShouldShowPushNotificationsUpsell or false
		end,
		getNotificationsCanReceiveExperience = function()
			if options.notificationsCanAccessExperience == nil then
				return true
			end
			return options.notificationsCanAccessExperience
		end,
		getDisableResellingCollectiblesForCompliance = function()
			return options.DisableResellingCollectiblesForCompliance or false
		end,
		getShowIllegalContentReportingUI = function()
			return showIllegalContentReportingUI or options.ShowIllegalContentReportingUI or false
		end,
		getEligibleForContentPostFeed = function()
			return options.EligibleForContentPostFeed or false
		end,
		getEligibleForExternalContentSharing = function()
			return options.EligibleForExternalContentSharing or false
		end,
		getEnableContinuousLoad = function()
			return options.EnableContinuousLoad or false
		end,
		getEnableAggregateLikesFavoritesCount = function()
			return options.EnableAggregateLikesFavoritesCount or false
		end,
		getShowUpdatedCameraPath = function()
			return options.showUpdatedCameraPath or false
		end,
		getRenameParentEmailForVerificationUpsell = function()
			if FFlagRenameParentEmailForVerificationUpsell() then
				return options.renameParentEmailForVerificationUpsell or false
			end
			return false
		end,

		getKeystrokeCollectionEnabled = function()
			if game:GetFastFlag("BehaviorCollectionControlEnabled") then
				return options.EnableKeystrokeCollection or false
			end
			return false
		end,

		getCanUsePlatformChat = function()
			if defineFastFlag8 then
				return options.CanUsePlatformChat or false
			end
			if FFlagAppChatOnConsoles then
				return options.CanUsePlatformChat2 or false
			end
			return options.CanUsePlatformChat or false
		end,

		getCanSeeChatTab = function()
			if defineFastFlag8 then
				return options.CanSeeChatTab or false
			end
			if FFlagAppChatOnConsoles then
				return options.CanSeeChatTab2 or false
			end
			return options.CanSeeChatTab or false
		end,

		getCanSeeFriendsTab = function(): boolean
			local dict = {
				ContextCard = true,
				ContextCardUkCopy = FFlagFriendsChatDiscloseUpdateSecondVersion,
				ConversationConsent = FFlagFriendsChatEnableConversationConsent,
				FriendCountGate = FFlagFriendsChatHasFriendsGate and not FFlagFriendsChatSuggestedUsers,
				VR = false,
				Console = false,
				Gamepad = false,
			}
			for _, friendsTabRequiredCapability in options.FriendsTabRequiredCapabilities or {} do
				if not dict[friendsTabRequiredCapability] then
					return false
				end
			end
			return true
		end,

		getHidesGamesTab = function()
			if FFlagEnableAndroidTvAppPolicies then
				return options.HidesGamesTab or false
			end
			return false
		end,

		getShowDisclaimerLinkForUnderageSignupsOnAllSignupPages = function()
			if not GetFFlagEnableMultiPageSignup() then
				return true
			end
			if options.ShowTermsAndPrivacyPolicyLinksForAllPagesU13Signup == nil then
				return true
			end
			return options.ShowTermsAndPrivacyPolicyLinksForAllPagesU13Signup
		end,
		getAgeCutoffForShowDisclaimerLinkForUnderageSignupsOnAllSignupPages = function()
			local fIntExclusiveFallbackExclusiveUnderageCutoff = GetFIntExclusiveFallbackExclusiveUnderageCutoffForMultiPageSignup()
			if not GetFFlagEnableMultiPageSignup() then
				return fIntExclusiveFallbackExclusiveUnderageCutoff
			end
			if options.AgeCutoffForShowDisclaimerLinkForUnderageSignupsOnAllSignupPages == nil then
				return fIntExclusiveFallbackExclusiveUnderageCutoff
			end
			return options.AgeCutoffForShowDisclaimerLinkForUnderageSignupsOnAllSignupPages
		end,
		getRobuxUpsellFlowMobile = function()
			return options.useMobileRobuxUpsellFlow or false
		end,
		getUsePaymentPlatformMicrosoftStore = function()
			if FFlagEnableMicrosoftStorePaymentsPlatform then
				return options.usePaymentPlatformMicrosoftStore or false
			end
			return false
		end,

		getMicSettingsDirectionsLocaleKey = function()
			return options.micSettingsDirectionsLocaleKey or nil
		end,
		getMicSettingsDeeplinkDirectionsLocaleKey = function()
			return options.micSettingsDeeplinkDirectionsLocaleKey or nil
		end,
		getRequiresAppRestartOnMicAccessChange = function()
			return options.requiresAppRestartOnMicAccessChange or false
		end,
		getRenameFriendsToConnections = function()
			if FFlagEnableFriendsRenamingForAll then
				return true
			end
			return options.renameFriendsToConnections or false
		end,
		getShareSheetEnabled = function()
			return options.shareSheetEnabled or false
		end,
		getShowAppIconSetting = function()
			return options.ShowAppIconSetting or false
		end,

		getAppThemesAccess = function()
			return options.AppThemesAccess
		end,
		getCanAccessTrustedContacts = function()
			return options.canAccessTrustedContacts or false
		end,
		getExperienceDetailsNoticeType = function()
			return options.experienceDetailsNoticeType or nil
		end,
		getRequiresOSAFriendingEducation = function()
			return options.requiresOSAFriendingEducation or false
		end,
		getSocialGraphSyncEnabled = function()
			return options.SocialGraphSyncEnabled or false
		end,
		getAccountDisambiguationDisabled = function()
			return options.AccountDisambiguationDisabled or false
		end,
		getHasWebViewSupportForFAE = function()
			return options.hasWebViewSupportForFAE or false
		end,
		getLinkedAuthEndpointsEnabled = function()
			return options.LinkedAuthEndpointsEnabled or false
		end,
		getLinkingPlatform = function()
			return options.LinkingPlatform or nil
		end,
		getUsePaymentPlatformMilkyWayStore = function()
			if FFlagEnableMilkyWayPaymentsPlatformV2 then
				return options.usePaymentPlatformMilkyWayStore or false
			end
			return false
		end,
		getScreentimeMoreTimeOptionEnabled = function()
			if FFlagEnableScreentimeMoreTimeOption then
				return options.ScreentimeMoreTimeOptionEnabled or false
			end
			return false
		end,
		getDisablePremiumEntrypoint = function()
			if defineFastFlag6 then
				return options.DisablePremiumEntrypoint or options.DisablePremiumEntryPoint or false
			end
			return false
		end,
		getDisableBlackbirdEntrypoints = function()
			if defineFastFlag7 then
				return options.DisableBlackbirdEntrypoints or false
			end
			return false
		end,
		getEnableGiftcardsWithRedeem = function()
			return options.EnableGiftcardsWithRedeem or false
		end,
		getGiftCardSourceRefOverride = function()
			return options.GiftCardSourceRefOverride or ""
		end,
		getSignupCheckboxDisabled = function()
			if defineFastFlag5 then
				return options.DisableSignupCheckbox or false
			end
			return false
		end,
		getShouldShowFaceIDText = function()
			if FFlagEnableFaceIDTextOnAddAuthMethodPage then
				return options.ShouldShowFaceIDText or false
			end
			return false
		end,

		getExcludeCrossDeviceSignIn = function()
			return options.ExcludeCrossDeviceSignIn or false
		end,
		getExcludePasskeyLogin = function()
			return options.ExcludePasskeyLogin or false
		end,
		getExcludeExternalIdentityLogin = function(): boolean
			return options.ExcludeExternalIdentityLogin ~= false
		end,
		getExternalIdentityAppleUsesBrowserSignIn = function()
			return options.ExternalIdentityAppleUsesBrowserSignIn or false
		end,
		getExcludeExternalIdentityOtherSignInOptions = function(): boolean
			return options.ExcludeExternalIdentityOtherSignInOptions ~= false
		end,

		getExcludeUsernamePasswordSignIn = function()
			return options.ExcludeUsernamePasswordSignIn or false
		end,
		getExcludeEmailPasswordSignIn = function()
			return options.ExcludeEmailPasswordSignIn or false
		end,
		getExcludePhoneNumberPasswordSignIn = function()
			return options.ExcludePhoneNumberPasswordSignIn or false
		end,
		getExcludeAccountSwitcher = function()
			return options.ExcludeAccountSwitcher or false
		end,
		getAccountSwitcherEnabled = function()
			return options.AccountSwitcherEnabled or false
		end,
		getAccountPickerEnabled = function()
			return options.AccountPickerEnabled or false
		end,
		getExcludeUsernameUpdateModeration = function()
			return options.ExcludeUsernameUpdateModeration or false
		end,
		getMorePageExitButtonEnabled = if FFlagEnableMorePageExitButtonSupport
			then function()
				return options.MorePageExitButtonEnabled or false
			end
			else nil,

		getMoreGridDirectionalLayoutPreferred = if FFlagEnableMorePageDirectionalLayoutRolloutFix
			then function()
				return options.MoreGridDirectionalLayoutPreferred or false
			end
			else nil,

		getShouldUseDMCCALegalDisclosureInApp = function()
			return options.ShouldUseDMCCALegalDisclosureInApp or false
		end,
		getCanAccessParty = function()
			if options.CanAccessParty == nil then
				return true
			end
			return options.CanAccessParty
		end,
		getRedeemTileEnabled = function()
			return options.RedeemTileEnabled or false
		end,

		getMomentsFeatureList = function()
			if text and text ~= "" then
				return string.split(text, ",")
			end
			return if options.MomentsFeatureList ~= nil then options.MomentsFeatureList else {}
		end,
		getShowInContextPersonalizedRecommendationsMomentsFeed = function()
			return options.showInContextPersonalizedRecommendationsMomentsFeed or false
		end,
		getShowInContextPersonalizedRecommendationsSearchOmnisearchExperiences = if FFlagSduiConditionalPropsAppPolicyCondition
			then function()
				return options.showInContextPersonalizedRecommendationsSearchOmnisearchExperiences or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsSearchPowerSearch = if FFlagSduiConditionalPropsAppPolicyCondition
			then function()
				return options.showInContextPersonalizedRecommendationsSearchPowerSearch or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsSearchMarketplace = if FFlagSduiConditionalPropsAppPolicyCondition or FFlagAXPersonalizedRecommendationsMenu
			then function()
				return options.showInContextPersonalizedRecommendationsSearchMarketplace or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsSearchOmnisearchGameItems = if FFlagSduiConditionalPropsAppPolicyCondition
			then function()
				return options.showInContextPersonalizedRecommendationsSearchOmnisearchGameItems or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsHomeRecommendedForYou = if FFlagSduiConditionalPropsAppPolicyCondition
			then function()
				return options.showInContextPersonalizedRecommendationsHomeRecommendedForYou or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsSettings = function()
			return options.showInContextPersonalizedRecommendationsSettings or false
		end,
		getShowInContextPersonalizedRecommendationsFriendsAddFriendsPeopleYouMayKnow = function()
			return options.showInContextPersonalizedRecommendationsFriendsAddFriendsPeopleYouMayKnow or false
		end,
		getShowInContextPersonalizedRecommendationsHomePeopleYouMayKnow = function()
			return options.showInContextPersonalizedRecommendationsHomePeopleYouMayKnow or false
		end,
		getShowInContextPersonalizedRecommendationsFriendsAddFriendsSearch = function()
			return options.showInContextPersonalizedRecommendationsFriendsAddFriendsSearch or false
		end,
		getShowInContextPersonalizedRecommendationsSearchOmnisearchPeople = function()
			return options.showInContextPersonalizedRecommendationsSearchOmnisearchPeople or false
		end,
		getShowInContextPersonalizedRecommendationsExperienceDetailsStore = function()
			return options.showInContextPersonalizedRecommendationsExperienceDetailsStore or false
		end,
		getSupportCenterEnabled = if GetFFlagEnableSupportCenter()
			then function()
				return options.SupportCenterEnabled or false
			end
			else nil,

		getShouldUseVibrationInsteadOfHaptics = function()
			return options.ShouldUseVibrationInsteadOfHaptics or false
		end,
		getRawPolicy = function()
			return options
		end,
		getStickyShortcutBarEnabled = function()
			return options.StickyShortcutBarEnabled or false
		end,
		getAccountType = if FFlagEnableCoreContentAccountType
			then function()
				return options.AccountType
			end
			else nil,

		getCoreContentBadgeText = function()
			return options.CoreContentBadgeText
		end,
		getShowUncheckedBadge = if FFlagEnableFlyoutUncheckedBadge or FFlagEnableNonFlyoutUncheckedBadge
			then function()
				return options.ShowUncheckedBadge
			end
			else nil,

		getShowUncheckedBadgeForAccountSwitcher = function()
			return options.ShowUncheckedBadge
		end,
		getShowGameAgeRating = function()
			return options.ShowGameAgeRating or false
		end,
		getDefaultTheme = function()
			return options.DefaultTheme
		end,
		getDevicePreferencesPersistentPresenceVariant = if fFlagMacMenuBarContentUpdates
			then function()
				return options.DevicePreferencesPersistentPresenceVariant
			end
			else nil,

		getCancelSearchOnLostFocus = if FFlagUsesCancelSearchAppPolicy
			then function()
				if options.CancelSearchOnLostFocus == nil then
					return true
				end
				return options.CancelSearchOnLostFocus
			end
			else nil,

		getCanViewBuild = if FFlagAppNavMyStatsTab
			then function()
				return options.CanViewBuild or false
			end
			else nil,

		getCanUseBuild = if FFlagAppNavMyStatsTab
			then function()
				return options.CanUseBuild or false
			end
			else nil,

		getCanViewBuildComingSoon = function()
			return options.CanViewBuildComingSoon or false
		end,
		getEnableInAppFeedbackAbuseReport = function()
			return options.EnableInAppFeedbackAbuseReport or false
		end,
		getShouldFullscreenElementsIgnoreSafeArea = function()
			return options.ShouldFullscreenElementsIgnoreSafeArea or false
		end,
		getPinExperienceTargetDestination = if FFlagAddPinExperienceTargetDestinationGUACPolicy
			then function()
				return options.PinExperienceTargetDestination or "HomeScreen"
			end
			else nil,

		getFlyoutSidePanelEnabled = function()
			return options.FlyoutSidePanelEnabled or false
		end,
		getLearnPlaceEnabled = function()
			return options.LearnPlaceEnabled or false
		end,
		getShowInContextPersonalizedRecommendationsInExperienceShop = function()
			return options.showInContextPersonalizedRecommendationsInExperienceShopRecommendedItems or false
		end,
		getShowInContextPersonalizedRecommendationsInExperienceBuyRobux = function()
			return options.showInContextPersonalizedRecommendationsInExperienceBuyRobux or false
		end,
		getShowInContextPersonalizedRecommendationsExperienceDetailsBuyRobux = function()
			return options.showInContextPersonalizedRecommendationsExperienceDetailsBuyRobux or false
		end,
		getShowInContextPersonalizedRecommendationsMarketplaceBuyRobux = function()
			return options.showInContextPersonalizedRecommendationsMarketplaceBuyRobux or false
		end,
		getShowInContextPersonalizedRecommendationsMarketplaceHome = if FFlagAXPersonalizedRecommendationsMenu
			then function()
				return options.showInContextPersonalizedRecommendationsMarketplaceHome or false
			end
			else nil,

		getShowInContextPersonalizedRecommendationsAvatarCustomize = if FFlagAXPersonalizedRecommendationsMenu
			then function()
				return options.showInContextPersonalizedRecommendationsAvatarCustomize or false
			end
			else nil,
	}
end

return AppFeaturePolicies