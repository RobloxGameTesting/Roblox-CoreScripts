local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local IXPService = game:GetService("IXPService")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)
local parent = GamePlayButton.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local VoiceChat = require(parent.VoiceChat)

local OpenCentralOverlayForVerifiedEnableVoice = VoiceChat.AgeVerificationOverlay.OpenCentralOverlayForVerifiedEnableVoice
local ApiPostRecordUserSeenModal = VoiceChat.AgeVerificationOverlay.ApiPostRecordUserSeenModal
local SetShowAgeVerificationOverlay = VoiceChat.AgeVerificationOverlay.SetShowAgeVerificationOverlay
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local GetFStringVoiceUpsellLayer = require(parent.SharedFlags).GetFStringVoiceUpsellLayer
local FFlagLuaAppCloudClientPlayButtonOffer = require(parent.SharedFlags).FFlagLuaAppCloudClientPlayButtonOffer

return function(key, callback, callback2)
	local roactService = useRoactService(RoactNetworking)
	local dispatch = useDispatch()
	local appPolicy = useAppPolicy(function(p)
		return {
			RequireExplicitVoiceConsent = p.RequireExplicitVoiceConsent(),
			showVoiceOptInOverlayEnabled = p.getShowVoiceUpsellV2(),
		}
	end)

	local result = useSelector(function(p)
		if p.ShowAgeVerificationOverlay[key] ~= nil then
			return p.ShowAgeVerificationOverlay[key]
		end
		return {}
	end)

	local isPlaceEnabledForVoice = result.isPlaceEnabledForVoice
	local isUniverseEnabledForVoice = result.isUniverseEnabledForVoice
	local showVoiceOptInOverlay = result.showVoiceOptInOverlay
	local elegibleToSeeVoiceUpsell = result.elegibleToSeeVoiceUpsell
	local isVoiceEnabled = result.isVoiceEnabled

	local callback3 = React.useCallback(function(p, p2: string?)
		if isUniverseEnabledForVoice and elegibleToSeeVoiceUpsell then
			local fStringVoiceUpsellLayer = GetFStringVoiceUpsellLayer()
			if fStringVoiceUpsellLayer ~= "" then
				IXPService:LogUserLayerExposure(fStringVoiceUpsellLayer)
			end
		end
		if showVoiceOptInOverlay and appPolicy.showVoiceOptInOverlayEnabled then
			dispatch(OpenCentralOverlayForVerifiedEnableVoice({
				launchGame = function()
					if FFlagLuaAppCloudClientPlayButtonOffer then
						callback(p, p2, { hasShownUpsell = true })
					else
						callback(p, p2)
					end
				end,
				RequireExplicitVoiceConsent = appPolicy.RequireExplicitVoiceConsent,
				postUserSeenModal = function()
					return dispatch(ApiPostRecordUserSeenModal.Fetch(roactService))
				end,
				setShowVoiceOptIn = function(showVoiceOptIn)
					dispatch(
						SetShowAgeVerificationOverlay(
							key,
							isPlaceEnabledForVoice,
							isUniverseEnabledForVoice,
							showVoiceOptIn.voiceEnabled,
							showVoiceOptIn.showVoiceOptInOverlay
						)
					)
				end,
			}))
		else
			callback2(p, p2)
		end
	end, {
		roactService,
		key,
		isPlaceEnabledForVoice,
		isUniverseEnabledForVoice,
		showVoiceOptInOverlay,
		appPolicy.showVoiceOptInOverlayEnabled,
		appPolicy.RequireExplicitVoiceConsent,
		isVoiceEnabled,
		callback,
		callback2,
		elegibleToSeeVoiceUpsell,
	})

	return callback3
end