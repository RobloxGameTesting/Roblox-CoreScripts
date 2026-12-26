local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)
local FetchGamePlayButtonData = require(GamePlayButton.FetchGamePlayButtonData)
local PlayButtonUpsellBody = require(GamePlayButton.PlayButtonUpsellBody)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local flaggedMutedError = require(parent.Loggers).flaggedMutedError
local GameHydrationReact = require(parent.GameHydrationReact)
local FetchUserSettingsAndOptions = require(parent.GameDetailRodux).FetchUserSettingsAndOptions
local Dash = require(parent.Dash)
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local OpenCloseOnlyInteractiveAlert = require(parent.DiscoveryRouting).OpenCloseOnlyInteractiveAlert
local OpenPlayButtonUpsellDialog = require(parent.DiscoveryRouting).OpenPlayButtonUpsellDialog
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local OpenAmpWizardContainer = require(parent.AmpUpsell).OpenAmpWizardContainer
local AmpUpsell = require(parent.AmpUpsell)
local authButtonClick = require(parent.AuthAnalytics).Events.authButtonClick
local LoggingProtocol = require(parent.LoggingProtocol)
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent

local delayedAmpWizardCompletionCallbackOverride = require(GamePlayButton.PlayButtonLaunchChecks.delayedAmpWizardCompletionCallbackOverride)

local throttlingPercentage = game:DefineFastInt("UnknownUpsellErrorEventHundredthsPercent", 0)
local text = game:DefineFastString(
	"LuaAppUpsellMaturityRatingToSettingMapping",
	"mild=NinePlus,moderate=ThirteenPlus,restricted=SeventeenPlus,unrated=ThirteenPlus"
)

local FFlagLuaAppParentUpsellPolicy = require(parent.SharedFlags).FFlagLuaAppParentUpsellPolicy
local FFlagLuaAppPlayButtonAmpAgeCheckFlow = require(parent.SharedFlags).FFlagLuaAppPlayButtonAmpAgeCheckFlow

local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpFeatureName

local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpNameSpace
local FFlagLuaAppVpcUpsellNamespace = require(parent.SharedFlags).FFlagLuaAppVpcUpsellNamespace

local FStringLuaAppVpcSettingsChangeAmpNameSpace = require(parent.SharedFlags).FStringLuaAppVpcSettingsChangeAmpNameSpace

local FStringLuaAppVpcAccountManagementAmpNameSpace = require(parent.SharedFlags).FStringLuaAppVpcAccountManagementAmpNameSpace
local FFlagLuaAppParentApprovedExperiences = require(parent.SharedFlags).FFlagLuaAppParentApprovedExperiences
local GetFFlagEnableAmpWizardVPCNavigationFix = require(parent.AmpUpsell).GetFFlagEnableAmpWizardVPCNavigationFix
local FFlagEnablePlayButtonWizardVPCPrologue = require(GamePlayButton.Flags.FFlagEnablePlayButtonWizardVPCPrologue)
local FFlagLuaAppPlayButtonOdpEventUniverseId = require(GamePlayButton.Flags.FFlagLuaAppPlayButtonOdpEventUniverseId)
local FFlagLuaAppGameJoinVpcUseUfo = require(GamePlayButton.Flags.FFlagLuaAppGameJoinVpcUseUfo)
local FFlagLuaAppPlayButtonWizardCloseDelay = require(parent.SharedFlags).FFlagLuaAppPlayButtonWizardCloseDelay
local FIntLuaAppPlayButtonWizardCloseDelayMs = require(parent.SharedFlags).FIntLuaAppPlayButtonWizardCloseDelayMs

local _ = {
	SelfUpdateSetting = "SelfUpdateSetting",
	ParentalConsent = "ParentalConsent",
	ContentAgeRestrictionVerification = "ContentAgeRestrictionVerification",
}

local function parseContentMaturityMappingString(text: string)
	if text == "" then
		return {}
	end

	local parts = {}

	local parts2 = string.split(text, ",")
	for _, text2 in parts2 do
		local parts3 = string.split(text2, "=")

		if #parts3 == 2 and parts3[1] ~= "" and parts3[2] ~= "" then
			parts[parts3[1]] = parts3[2]
		else
			error(`Invalid content maturity mapping string {text}`)
		end
	end

	return parts
end

local function safeParseContentMaturityMappingString(text: string)
	local success, result = pcall(function()
		return parseContentMaturityMappingString(text)
	end)

	if not success then
		flaggedMutedError(
			"ExperienceParentalControlsUpsellContentMaturityMappingParsingError",
			`Error parsing content maturity mapping string {text}, error is: {result}`
		)

		return {}
	end

	return result
end

local optionValues = safeParseContentMaturityMappingString(text)

return function(universeId: string, callback, pageName: string?)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppEventIngestService)
	local dispatch = useDispatch()
	local vpcLauncher = if FFlagLuaAppGameJoinVpcUseUfo then AmpUpsell.useVpcLauncher() else nil

	local result = useSelector(function(p)
		local ageRecommendation = p.AgeRecommendations[universeId]

		if
			ageRecommendation
			and ageRecommendation.summary
			and ageRecommendation.summary.ageRecommendation
			and ageRecommendation.summary.ageRecommendation.contentMaturity
		then
			return ageRecommendation.summary.ageRecommendation.contentMaturity
		end
		return nil
	end)

	local gameInfo = GameHydrationReact.useGameInfo(universeId)
	local contentMaturity = gameInfo and gameInfo.contentMaturity

	local contentMaturityRating = result or contentMaturity

	local localization = useLocalization({
		unplayableTitleText = "Feature.ExperienceDetails.RestrictedUnplayableModal.Label.Title",
		unplayableBodyText = "Feature.ExperienceDetails.RestrictedUnplayableModal.Label.Body",
		unplayableButtonText = "Feature.ExperienceDetails.RestrictedUnplayableModal.Action.Ok",
		askYourParentTitleText = "Feature.ExperienceDetails.AskYourParentModal.Label.Title",
		askYourParentBodyText = "Feature.ExperienceDetails.AskYourParentModal.Label.Body",
		askYourParentToAllowGameBodyText = FFlagLuaAppParentApprovedExperiences
			and "Feature.ExperienceDetails.AskYourParentToAllowGameModal.Label.Body"
			or nil,
		askYourParentActionButtonText = "Feature.ExperienceDetails.AskYourParentModal.Action.AskNow",
		askYourParentCancelButtonText = "Feature.ExperienceDetails.AskYourParentModal.Action.Cancel",
		consoleSelfUpdateSettingTitleText = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Console.Label.Title",
		consoleSelfUpdateSettingBodyText = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Console.Label.Body",
		consoleSelfUpdateSettingButtonText = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Console.Action.Ok",
	})

	local callback2 = React.useCallback(
		function(p, p2, p3, p4, p5, p6, p7, p8)
			dispatch(
				OpenAmpWizardContainer(
					p,
					p2,
					p3,
					p4,
					if FFlagLuaAppPlayButtonAmpAgeCheckFlow then p5 else nil,
					if FFlagLuaAppPlayButtonAmpAgeCheckFlow or FFlagLuaAppVpcUpsellNamespace then p6 else nil,
					nil,
					nil,
					if FFlagLuaAppPlayButtonWizardCloseDelay then p7 else nil,
					if FFlagEnablePlayButtonWizardVPCPrologue and p8 then true else nil,
					if FFlagEnablePlayButtonWizardVPCPrologue then p8 else nil
				)
			)
		end,
		{ dispatch }
	)

	local callback3 = React.useCallback(
		function(featureName, localizationStrings, onCloseModal, onCancelled)
			local v = {
				name = AppPage.AccountSettingsUpsell,
				extraProps = {
					featureName = featureName,
					localizationStrings = localizationStrings,
					onCloseModal = onCloseModal,
					onCancelled = onCancelled,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v), true)
			else
				dispatch(navigateDown(v, true))
			end
		end,
		{ dispatch }
	)

	local callback4 = React.useCallback(
		function(p, p2, p3, p4, p5, p6, p7)
			dispatch(
				OpenPlayButtonUpsellDialog(
					p,
					p2,
					p3,
					p4,
					p5,
					p6,
					p7
				)
			)
		end,
		{ dispatch }
	)

	local callback5 = React.useCallback(function(p, p2, p3, p4, p5)
		dispatch(OpenCloseOnlyInteractiveAlert(p, p2, p3, p4, p5))
	end, { dispatch })

	local callback6 = React.useCallback(function()
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
		else
			dispatch(navigateBack(true))
		end
	end, { dispatch })

	local callback7 = React.useCallback(function()
		dispatch(closeCentralOverlay())
	end, { dispatch })

	local onComplete = React.useCallback(function()
		dispatch(FetchGamePlayButtonData.Fetch(roactService, universeId, true))
	end, { dispatch, roactService, universeId })

	local callback8 = React.useCallback(function()
		callback6()

		onComplete()
	end, { callback6, onComplete })

	local onCloseModal = React.useCallback(function()
		callback7()

		authButtonClick("gameJoinContentMaturityLock", "cancelAskParent")

		onComplete()
	end, { callback7, onComplete })

	local callback9
	if FFlagEnablePlayButtonWizardVPCPrologue then
		callback9 = React.useCallback(
			function(bodyText: string)
				return {
					config = {
						titleText = localization.askYourParentTitleText,

						bodyText =
							if FFlagLuaAppGameJoinVpcUseUfo or FFlagLuaAppVpcUpsellNamespace then bodyText else nil,

						bodyContent = React.createElement(PlayButtonUpsellBody, {
							bodyText = bodyText,
							onCloseModal = onCloseModal,
						}),
						confirmText = localization.askYourParentActionButtonText,
						cancelText = localization.askYourParentCancelButtonText,
						cancelFirst = true,
						dialogSize = "Medium",
						hasBackdrop = true,
						onCloseCancels = true,
					},
					onConfirm = function()
						authButtonClick("gameJoinContentMaturityLock", "askParent")
					end,
					onCancel = function()
						authButtonClick("gameJoinContentMaturityLock", "cancelAskParent")
					end,

					odpEventUniverseId = if FFlagLuaAppPlayButtonOdpEventUniverseId then universeId else nil,
				}
			end,
			{
				localization.askYourParentTitleText,
				localization.askYourParentActionButtonText,
				localization.askYourParentCancelButtonText,
				onCloseModal,
				if FFlagLuaAppPlayButtonOdpEventUniverseId then universeId else nil,
			}
		)
	end

	local callback10 = React.useCallback(
		function(contentAgeRestriction: string?, p)
			callback7()

			if not FFlagEnablePlayButtonWizardVPCPrologue then
				authButtonClick("gameJoinContentMaturityLock", "askParent")
			end

			local featureName = FFlagLuaAppParentApprovedExperiences and "CanApproveExperience" or "CanChangeSetting"

			local nameSpace
			if not FFlagLuaAppVpcUpsellNamespace then
				nameSpace = nil
			elseif FFlagLuaAppParentApprovedExperiences then
				nameSpace = FStringLuaAppVpcAccountManagementAmpNameSpace
			else
				nameSpace = FStringLuaAppVpcSettingsChangeAmpNameSpace
			end

			local v
			if FFlagLuaAppParentApprovedExperiences then
				v = { universeId = universeId, experienceManagementAction = "Approve" }
			else
				v = { contentAgeRestriction = contentAgeRestriction }
			end
			local completionCallback = if GetFFlagEnableAmpWizardVPCNavigationFix() then onComplete else callback6
			local prologueOptions = if FFlagEnablePlayButtonWizardVPCPrologue then p else nil

			if vpcLauncher then
				vpcLauncher({
					request = {
						requestType = FFlagLuaAppParentApprovedExperiences and "ManageExperience" or "UpdateUserSetting",
						requestDetails = v,
					},
					legacy = {
						featureName = featureName,
						nameSpace = nameSpace,
						recourseData = v,
						entryPointEventCtx = "gameJoinContentMaturityLock",
						completionCallback = completionCallback,
						usePrologue = if prologueOptions then true else nil,
						prologueOptions = prologueOptions,
					},

					onComplete = onComplete,
				})
				return
			end

			callback2(
				featureName,
				completionCallback,
				v,
				"gameJoinContentMaturityLock",
				nil,
				nameSpace,
				nil,
				prologueOptions
			)
		end,
		{
			callback2,
			if GetFFlagEnableAmpWizardVPCNavigationFix() then onComplete else nil,
			if not GetFFlagEnableAmpWizardVPCNavigationFix() then callback6 else nil,
			callback7,
			vpcLauncher,
			if FFlagLuaAppGameJoinVpcUseUfo then onComplete else nil,
			if FFlagLuaAppParentApprovedExperiences or FFlagEnablePlayButtonWizardVPCPrologue and FFlagLuaAppPlayButtonOdpEventUniverseId then universeId else nil,
		}
	)

	local callback11 = React.useCallback(function(upsellName: string, p: string?)
		unlockPlayIntent(roactService2, {
			universeId = universeId,
			upsellName = upsellName,
			playabilityStatus = if FFlagLuaAppParentApprovedExperiences
				then p or PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
				else PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls,
			pageName = pageName,
		})
	end, { roactService2, universeId, pageName })

	local appPolicy
	if FFlagLuaAppParentUpsellPolicy then
		appPolicy = useAppPolicy(function(p)
			return p.getShouldShowVpcPlayButtonUpsells()
		end)
	end

	local appPolicy2 = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local callback12
	if FFlagLuaAppParentApprovedExperiences then
		callback12 = React.useCallback(function(p)
			if FFlagLuaAppParentUpsellPolicy and not appPolicy then
				callback(p)

				callback11(
					"GameLaunch",
					PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
				)
				return
			end

			if FFlagEnablePlayButtonWizardVPCPrologue then
				callback10(nil, callback9(localization.askYourParentToAllowGameBodyText))
			else
				callback4(
					localization.askYourParentTitleText,
					localization.askYourParentToAllowGameBodyText,
					localization.askYourParentActionButtonText,
					localization.askYourParentCancelButtonText,
					callback10,
					onCloseModal,
					onCloseModal
				)
			end

			callback11(
				"ParentApprovedExperience",
				PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
			)
		end, {
			callback4,
			callback10,
			onCloseModal,
			callback11,
			callback,
			appPolicy,
			localization.askYourParentTitleText,
			localization.askYourParentToAllowGameBodyText,
			localization.askYourParentActionButtonText,
			localization.askYourParentCancelButtonText,
			if FFlagEnablePlayButtonWizardVPCPrologue then callback9 else nil,
		})
	end

	local callback13 = React.useCallback(function(p)
		if FFlagLuaAppParentUpsellPolicy and not appPolicy then
			callback(p)

			callback11("GameLaunch")
			return
		end

		FetchUserSettingsAndOptions(roactService):andThen(function(p2)
			local contentAgeRestriction = p2.contentAgeRestriction

			if not contentAgeRestriction or not contentMaturityRating then
				flaggedMutedError(
					"ExperienceParentalControlsUpsellUnknownContentMaturityRating",
					`Unknown content maturity rating {contentMaturityRating} or age restriction setting {contentAgeRestriction} for Contextual Parental Controls upsell on play button click`
				)
				callback(p)

				callback11("GameLaunch")
				return
			end

			assert(contentMaturityRating, "Content maturity rating must be present to show correct upsell")

			if not optionValues[contentMaturityRating] then
				LoggingProtocol.default:logRobloxTelemetryEvent({
					eventName = "ExperienceParentalControlsUpsellUnexpectedContentMaturityRating",
					backends = { LoggingProtocol.TelemetryBackends.Points },
					throttlingPercentage = throttlingPercentage,
					lastUpdated = { 25, 8, 26 },
					description = "Unexpected content maturity rating for Contextual Parental Controls upsell on play button click",
				}, { Enum.TelemetryStandardizedField.AddOsInfo }, {
					eventName = "ExperienceParentalControlsUpsellUnexpectedContentMaturityRating",
					contentMaturityRating = contentMaturityRating,
					universeId = universeId,
				})
				callback(p)

				callback11("GameLaunch")
				return
			end

			local optionValue = optionValues[contentMaturityRating]

			local result = Dash.find(contentAgeRestriction.options, function(option)
				return option and option.option and option.option.optionValue == optionValue or false
			end)

			if result then
				local requirement = result.requirement

				if requirement == "SelfUpdateSetting" then
					if appPolicy2 then
						callback3(
							"gameJoinContentMaturityLock",
							{
								title = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Label.Title",
								message = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Label.Body",
								buttonCancel = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Action.Cancel",
								buttonSettings = "Feature.ExperienceDetails.UpdateMaturitySettingModal.Action.GoToSettings",
							},
							callback8,
							callback8
						)
					else
						callback5(
							localization.consoleSelfUpdateSettingTitleText,
							localization.consoleSelfUpdateSettingBodyText,
							callback7,
							localization.consoleSelfUpdateSettingButtonText,
							true
						)
					end
				elseif requirement == "ParentalConsent" then
					if FFlagEnablePlayButtonWizardVPCPrologue then
						callback10(
							result.option.optionValue,
							callback9(localization.askYourParentBodyText)
						)
					else
						callback4(
							localization.askYourParentTitleText,
							localization.askYourParentBodyText,
							localization.askYourParentActionButtonText,
							localization.askYourParentCancelButtonText,
							function()
								callback10(result.option.optionValue)
							end,
							onCloseModal,
							onCloseModal
						)
					end
				elseif requirement == "ContentAgeRestrictionVerification" then
					callback2(
						if FFlagLuaAppPlayButtonAmpAgeCheckFlow then FStringLuaAppPlayButtonAgeCheckAmpFeatureName else "ShouldNotPromptSeventeenPlusSettingVerifications",
						onComplete,
						nil,
						if FFlagLuaAppPlayButtonAmpAgeCheckFlow then (if pageName then `gameJoinContentMaturityLock-{pageName}` else "gameJoinContentMaturityLock") else nil,
						nil,
						if FFlagLuaAppPlayButtonAmpAgeCheckFlow then FStringLuaAppPlayButtonAgeCheckAmpNameSpace else nil,
						if FFlagLuaAppPlayButtonWizardCloseDelay then delayedAmpWizardCompletionCallbackOverride(
							onComplete,
							FIntLuaAppPlayButtonWizardCloseDelayMs
						) else nil
					)
				else
					flaggedMutedError(
						"ExperienceParentalControlsUnknownUpsellRequirement",
						`Unknown requirement {requirement} for ContentAgeRestriction option {result} on play button click`
					)
					callback(p)
				end

				callback11(requirement or "GameLaunch")
			else
				callback5(
					localization.unplayableTitleText,
					localization.unplayableBodyText,
					callback7,
					localization.unplayableButtonText,
					true
				)

				callback11("RestrictedUnplayableOptionNotFound")
			end
		end, function()
			callback(p)

			callback11("GameLaunch")
		end)
	end, {
		roactService,
		universeId,
		callback,
		contentMaturityRating,
		dispatch,
		callback3,
		callback2,
		callback5,
		callback4,
		callback10,
		callback8,
		onCloseModal,
		callback7,
		if FFlagLuaAppPlayButtonAmpAgeCheckFlow then onComplete else nil,
		callback11,
		localization.unplayableTitleText,
		localization.unplayableBodyText,
		localization.unplayableButtonText,
		localization.askYourParentTitleText,
		localization.askYourParentBodyText,
		localization.askYourParentActionButtonText,
		localization.askYourParentCancelButtonText,
		localization.consoleSelfUpdateSettingTitleText,
		localization.consoleSelfUpdateSettingBodyText,
		localization.consoleSelfUpdateSettingButtonText,
		appPolicy,
		appPolicy2,
		pageName,
		if FFlagEnablePlayButtonWizardVPCPrologue then callback9 else nil,
	})

	return callback13, if FFlagLuaAppParentApprovedExperiences then callback12 else nil
end