local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local FetchGamePlayButtonData = require(GamePlayButton.FetchGamePlayButtonData)
local PlaytestUnlockUpsell = require(GamePlayButton.PlaytestUnlockUpsell)
local PlayButtonStates = require(GamePlayButton.PlayButtonStates)
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)

local delayedAmpWizardCompletionCallbackOverride = require(GamePlayButton.PlayButtonLaunchChecks.delayedAmpWizardCompletionCallbackOverride)

local parent = GamePlayButton.Parent
local useUpdatePlaytestSettingsUpsell = require(parent.BuildExperiencePlaytestLaunch.useUpdatePlaytestSettingsUpsell)
local useTrustedFriendsPlaytestUpsell = require(parent.BuildExperiencePlaytestLaunch.useTrustedFriendsPlaytestUpsell)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useStore = RoactUtils.Hooks.RoactRodux.useStore
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local PlayabilityRodux = require(parent.PlayabilityRodux)
local ApiFetchPlayabilityStatus = PlayabilityRodux.PlayabilityStatus.ApiFetchPlayabilityStatus
local OpenAmpWizardContainer = require(parent.AmpUpsell).OpenAmpWizardContainer
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent
local invalidPlayIntent = require(parent.DiscoveryAnalytics).Events.invalidPlayIntent

local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpFeatureName

local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpNameSpace
local FFlagLuaAppPlayButtonWizardCloseDelay = require(parent.SharedFlags).FFlagLuaAppPlayButtonWizardCloseDelay
local FIntLuaAppPlayButtonWizardCloseDelayMs = require(parent.SharedFlags).FIntLuaAppPlayButtonWizardCloseDelayMs

local FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability = require(parent.SharedFlags).FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability

local Type = PlaytestUnlockUpsell.Type

return function(p, universeId: string, callback, p2: string, pageName: string?, p3: string?)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppEventIngestService)
	local dispatch = useDispatch()
	local store = useStore()
	local updatePlaytestSettingsUpsell = useUpdatePlaytestSettingsUpsell()

	local callback2 = React.useCallback(function()
		dispatch(FetchGamePlayButtonData.Fetch(roactService, universeId, true))
	end, { dispatch, roactService, universeId })

	local trustedFriendsPlaytestUpsell = useTrustedFriendsPlaytestUpsell(
		p3,
		if FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability then callback2 else nil
	)

	local callback3 = React.useCallback(
		function(upsellName: string, playabilityStatus: string?)
			unlockPlayIntent(roactService2, {
				universeId = universeId,
				upsellName = upsellName,
				playabilityStatus = playabilityStatus,
				pageName = pageName,
			})
		end,
		{
			roactService2,
			universeId,
			pageName,
		}
	)

	local callback4 = React.useCallback(function(playabilityStatus: string?)
		invalidPlayIntent(p2, {
			universeId = universeId,
			playButtonState = PlayButtonStates.Playtest,
			playabilityStatus = playabilityStatus or "None",
		})
	end, {
		p2,
		universeId,
	})

	local callback5 = React.useCallback(
		function(p: string?)
			dispatch(
				OpenAmpWizardContainer(
					FStringLuaAppPlayButtonAgeCheckAmpFeatureName,
					callback2,
					nil,
					if pageName then `gameJoinAgeCheckRequired-{pageName}` else "gameJoinAgeCheckRequired",
					nil,
					FStringLuaAppPlayButtonAgeCheckAmpNameSpace,
					nil,
					nil,
					if FFlagLuaAppPlayButtonWizardCloseDelay then delayedAmpWizardCompletionCallbackOverride(
						callback2,
						FIntLuaAppPlayButtonWizardCloseDelayMs
					) else nil
				)
			)

			callback3("AgeCheckRequired", p)
		end,
		{
			dispatch,
			callback2,
			pageName,
			callback3,
		}
	)

	local callback6 = React.useCallback(
		function(p4, p5: string?)
			local function launchPrivatePlaytest() -- 1 equivalent call inferred from this helper
				callback(p4, p5)
			end

			local function handlePrivatePlaytestInfo(privatePlaytestInfo)
				if privatePlaytestInfo == nil then
					callback4(nil)
					return
				end

				if privatePlaytestInfo.isPlayable then
					launchPrivatePlaytest() -- inferred equivalent call
					return
				end

				local playabilityStatus = privatePlaytestInfo.playabilityStatus
				local kind = PlaytestUnlockUpsell.getType(playabilityStatus)
				if kind == Type.AgeVerification then
					callback5(playabilityStatus)
				elseif kind == Type.UpdatePlaytestSettings then
					updatePlaytestSettingsUpsell()
					callback3("UpdatePlaytestSettings", playabilityStatus)
				elseif kind == Type.TrustedFriends then
					trustedFriendsPlaytestUpsell()
					callback3("TrustedFriendRequired", playabilityStatus)
				else
					callback4(playabilityStatus)
				end
			end

			dispatch(ApiFetchPlayabilityStatus.Fetch(roactService, { universeId }))
				:andThen(function()
					local entry = store:getState().PlayabilityStatus[universeId]
					handlePrivatePlaytestInfo(entry and entry.privatePlaytestInfo or nil)
				end)
				:catch(function()
					handlePrivatePlaytestInfo(p and p.privatePlaytestInfo or nil)
				end)
		end,
		{
			dispatch,
			roactService,
			universeId,
			store,
			callback,
			p,
			callback5,
			updatePlaytestSettingsUpsell,
			trustedFriendsPlaytestUpsell,
			callback3,
			callback4,
		}
	)

	return callback6
end