local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local NotificationModalsManager = require(parent.NotificationModalsManager)

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local AmpUpsell = require(parent.AmpUpsell)
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer
local InExpAmpWizardController = AmpUpsell.InExpAmpWizardController
local GetFFlagEnableAmpWizardVPCNavigationFix = AmpUpsell.GetFFlagEnableAmpWizardVPCNavigationFix
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local SocialUpsell = require(parent.SocialUpsell)
local useSocialUpsellOverlayController = SocialUpsell.Hooks.useSocialUpsellOverlayController
local SocialUpsellType = SocialUpsell.Enums.SocialUpsellType
local UpsellEntrySurfaceType = SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType
local UpsellComponent = SocialUpsell.Analytics.Enum.UpsellComponent

local legacyUseStandalone = game:DefineFastFlag("TCOpenAmpInGame", false)

local FFlagEnableTrustedFriendsWizardVPCPrologue = require(TrustedContacts.Flags.FFlagEnableTrustedFriendsWizardVPCPrologue)
local FFlagLuaAppTrustedContactsVpcUseUfo = require(TrustedContacts.Flags.FFlagLuaAppTrustedContactsVpcUseUfo)

local Types = require(TrustedContacts.Common.Types)

local outcomeSet = { Cancel = true, Back = true, Close = true, Acknowledge = true }
local outcomeSet2 = { Error = true, RateLimited = true, Failure = true }

local function useOpenVpc(showToast)
	local vpcLauncher = AmpUpsell.useVpcLauncher()
	local somethingIsWrong = useLocalization({ somethingIsWrong = "Feature.Toast.NetworkingError.SomethingIsWrong" }).somethingIsWrong

	return React.useCallback(function(data)
		vpcLauncher({
			request = {
				requestType = "AddTrustedConnection",
				requestDetails = { targetUserId = data.recourseData.targetUserId },
			},
			legacy = {
				featureName = data.featureName,
				nameSpace = data.nameSpace,
				recourseData = data.recourseData,
				extraParameters = data.extraParameters,
				entryPointEventCtx = data.entryPointEventCtx,
				completionCallback = data.completionCallback,
				usePrologue = if FFlagEnableTrustedFriendsWizardVPCPrologue then data.usePrologue else nil,
				prologueOptions = if FFlagEnableTrustedFriendsWizardVPCPrologue then data.prologueOptions else nil,
			},

			legacyUseStandalone = legacyUseStandalone,
			popBeforeLegacyCompletion = not legacyUseStandalone and not GetFFlagEnableAmpWizardVPCNavigationFix(),
			onComplete = function(p)
				local outcome = p.outcome or ""
				if p.reason == "Error" or p.reason == "Completed" and outcomeSet2[outcome] then
					showToast(somethingIsWrong)
				elseif p.reason == "Completed" and not outcomeSet[outcome] then
					data.completionCallback(nil, nil)
				end
			end,
		})
	end, { vpcLauncher, showToast, somethingIsWrong })
end

local function useExternalNavigationSetUp(p)
	local dispatch = useDispatch()

	local flag = game.GameId ~= 0
	local socialUpsellOverlayController = useSocialUpsellOverlayController(flag)

	local showToast = React.useCallback(function(toastTitle: string)
		NotificationModalsManager.SetUIBloxToast({
			sequenceNumber = DateTime.now().UnixTimestamp,
			toastTitle = toastTitle,
		})
	end, {})

	local openWebView = useOpenWebView()

	local openAmpWizard = React.useCallback(function(data)
		local function fn(a, b)
			if not legacyUseStandalone and not GetFFlagEnableAmpWizardVPCNavigationFix() then
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.back(true)
				else
					dispatch(navigateBack(true))
				end
			end
			data.completionCallback(a, b)
		end

		if FFlagEnableTrustedFriendsWizardVPCPrologue then
			if legacyUseStandalone then
				InExpAmpWizardController.OpenAmpWizardContainerInExp(
					data.featureName,
					fn,
					data.recourseData,
					data.entryPointEventCtx,
					data.extraParameters,
					data.nameSpace,
					nil,
					nil,
					nil,
					data.usePrologue,
					data.prologueOptions
				)
			else
				dispatch(OpenAmpWizardContainer(
					data.featureName,
					fn,
					data.recourseData,
					data.entryPointEventCtx,
					data.extraParameters,
					data.nameSpace,
					nil,
					nil,
					nil,
					data.usePrologue,
					data.prologueOptions
				))
			end
		elseif legacyUseStandalone then
			InExpAmpWizardController.OpenAmpWizardContainerInExp(
				data.featureName,
				fn,
				data.recourseData,
				data.entryPointEventCtx,
				data.extraParameters,
				data.nameSpace
			)
		else
			dispatch(
				OpenAmpWizardContainer(
					data.featureName,
					fn,
					data.recourseData,
					data.entryPointEventCtx,
					data.extraParameters,
					data.nameSpace
				)
			)
		end
	end, { dispatch })

	local callback = React.useCallback(function()
		if p.onClosed then
			p.onClosed()
		elseif p.navigation then
			p.navigation.pop()
		end
	end, { p, p.navigation })

	local shareUrl = React.useCallback(function(p)
		default:shareUrl(p)
	end, {})

	local openFacialAgeEstimationUpsell = React.useCallback(function(data)
		local upsellEntrySurface
		if flag then
			upsellEntrySurface = UpsellEntrySurfaceType.TrustedFriendsInExperience
		else
			upsellEntrySurface = UpsellEntrySurfaceType.TrustedFriends
		end

		socialUpsellOverlayController.openSocialOverlay(SocialUpsellType.FacialAgeEstimation, {
			upsellEntrySurface = upsellEntrySurface,
			upsellEntryComponent = UpsellComponent.Modal,
			entryPointEventCtx = SocialUpsellType.FacialAgeEstimation .. upsellEntrySurface,
			shouldIncludeVPC = true,
			onSuccess = data and data.onSuccess,
			onFailure = data and data.onFailure,
			onAccept = data and data.onAccept,
			onDismiss = callback,
		})
	end, { callback, flag, socialUpsellOverlayController.openSocialOverlay })

	local openVpc = if FFlagLuaAppTrustedContactsVpcUseUfo then useOpenVpc(showToast) else nil

	return {
		closeModal = callback,
		openAmpWizard = openAmpWizard,
		openVpc = openVpc,
		openFacialAgeEstimationUpsell = openFacialAgeEstimationUpsell,
		showToast = showToast,
		openWebView = openWebView,
		shareUrl = shareUrl,
	}
end

return useExternalNavigationSetUp