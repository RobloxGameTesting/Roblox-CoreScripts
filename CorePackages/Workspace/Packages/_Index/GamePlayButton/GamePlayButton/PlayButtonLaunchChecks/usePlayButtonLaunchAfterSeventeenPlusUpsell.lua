local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)
local GetFFlagLuaAppFetchPlayabilityKillSwitch = require(GamePlayButton.Flags.GetFFlagLuaAppFetchPlayabilityKillSwitch)
local FetchGamePlayButtonData = require(GamePlayButton.FetchGamePlayButtonData)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum
local PlayabilityRodux = require(parent.PlayabilityRodux)
local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo
local openAgeVerificationModal = require(parent.VoiceChat).AgeVerificationOverlay.OpenAgeVerificationModal

local useContextualParentalControlsUpsell = require(GamePlayButton.PlayButtonLaunchChecks.useContextualParentalControlsUpsell)

local delayedAmpWizardCompletionCallbackOverride = require(GamePlayButton.PlayButtonLaunchChecks.delayedAmpWizardCompletionCallbackOverride)
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent
local OpenAmpWizardContainer = require(parent.AmpUpsell).OpenAmpWizardContainer

local FFlagLuaAppPlayButtonAmpAgeCheckFlow = require(parent.SharedFlags).FFlagLuaAppPlayButtonAmpAgeCheckFlow

local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpFeatureName

local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpNameSpace
local FFlagLuaAppParentApprovedExperiences = require(parent.SharedFlags).FFlagLuaAppParentApprovedExperiences
local FFlagLuaAppPlayButtonWizardCloseDelay = require(parent.SharedFlags).FFlagLuaAppPlayButtonWizardCloseDelay
local FIntLuaAppPlayButtonWizardCloseDelayMs = require(parent.SharedFlags).FIntLuaAppPlayButtonWizardCloseDelayMs
local text = FFlagLuaAppPlayButtonAmpAgeCheckFlow and "gameJoinAgeCheckRequired" or nil
return function(p, universeId, callback, pageName: string?)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppEventIngestService)

	local dispatch = useDispatch()

	local callback2 = React.useCallback(function(upsellName)
		unlockPlayIntent(roactService2, {
			universeId = universeId,
			upsellName = upsellName,
			playabilityStatus = p and p.playabilityStatus or nil,
			pageName = pageName,
		})
	end, {
		roactService2,
		universeId,
		p,
		pageName,
	})

	local contextualParentalControlsUpsell
	local fn
	if FFlagLuaAppParentApprovedExperiences then
		contextualParentalControlsUpsell, fn = useContextualParentalControlsUpsell(universeId, callback, pageName)
	else
		contextualParentalControlsUpsell = useContextualParentalControlsUpsell(universeId, callback, pageName)
	end

	local callback3
	if FFlagLuaAppPlayButtonAmpAgeCheckFlow then
		callback3 = React.useCallback(function()
			dispatch(FetchGamePlayButtonData.Fetch(roactService, universeId, true))
		end, { dispatch, roactService, universeId })
	end

	local callback4 = React.useCallback(function(p2, p3: string?)
		if p then
			local v = true
			if p.playabilityStatus ~= PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser then
				v = p.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
					or FFlagLuaAppPlayButtonAmpAgeCheckFlow
						and p.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired
					or FFlagLuaAppParentApprovedExperiences
						and p.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
			end

			if v and not GetFFlagLuaAppFetchPlayabilityKillSwitch() then
				dispatch(FetchGamePlayabilityAndProductInfo.Fetch(roactService, universeId))
					:andThen(function(p)
						local v = true
						if p ~= PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser then
							v = FFlagLuaAppPlayButtonAmpAgeCheckFlow
								and p == PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired
						end

						if v then
							if FFlagLuaAppPlayButtonAmpAgeCheckFlow then
								dispatch(
									OpenAmpWizardContainer(
										FStringLuaAppPlayButtonAgeCheckAmpFeatureName,
										callback3,
										nil,
										if pageName then `{text}-{pageName}` else text,
										nil,
										FStringLuaAppPlayButtonAgeCheckAmpNameSpace,
										nil,
										nil,
										if FFlagLuaAppPlayButtonWizardCloseDelay then delayedAmpWizardCompletionCallbackOverride(
											callback3,
											FIntLuaAppPlayButtonWizardCloseDelayMs
										) else nil
									)
								)
							else
								dispatch(openAgeVerificationModal(universeId))
							end

							callback2(
								FFlagLuaAppPlayButtonAmpAgeCheckFlow and "AgeCheckRequired"
									or "AgeVerificationUnverifiedSeventeenPlusUser"
							)
						elseif p == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls then
							contextualParentalControlsUpsell()
						elseif
							FFlagLuaAppParentApprovedExperiences
							and p == PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
						then
							fn(p2, p3)
						else
							callback(p2, p3)

							callback2("GameLaunch")
						end
					end)
					:catch(function()
						callback(p2, p3)

						callback2("GameLaunch")
					end)
			else
				callback(p2, p3)
			end
		else
			callback(p2, p3)
		end
	end, {
		roactService,
		universeId,
		p,
		callback,
		callback2,
		contextualParentalControlsUpsell,
		if FFlagLuaAppParentApprovedExperiences then fn else nil,
		if FFlagLuaAppPlayButtonAmpAgeCheckFlow then callback3 else nil,
		if FFlagLuaAppPlayButtonAmpAgeCheckFlow then dispatch else nil,
		pageName,
	})
	return callback4
end