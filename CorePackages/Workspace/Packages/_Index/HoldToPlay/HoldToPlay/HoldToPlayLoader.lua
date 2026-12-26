local HoldToPlay = script:FindFirstAncestor("HoldToPlay")
local parent = HoldToPlay.Parent

local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactNetworking = RoactServiceTags.RoactNetworking
local AppSessionService = RoactServiceTags.AppSessionService

local GamePlayButton = require(parent.GamePlayButton)
local useOnPlayButtonCallback = GamePlayButton.useOnPlayButtonCallback
local usePlayButtonState = GamePlayButton.usePlayButtonState
local PlayButtonStates = GamePlayButton.PlayButtonStates

local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType

local ExperienceAnalytics = require(parent.ExperienceAnalytics)
local HoldToPlayLauncher = ExperienceAnalytics.Constants.Context.HoldToPlayLauncher

local function HoldToPlayLoader(data)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppSessionService)
	local playButtonState = usePlayButtonState(roactService, data.universeId)
	local onPlayButtonCallback = useOnPlayButtonCallback(data.universeId, nil, HoldToPlayLauncher, nil, nil)

	React.useEffect(
		function()
			local playButtonState2 = playButtonState.playButtonState
			if data.shouldAttemptLaunch then
				SetGamePlaySession(roactService2, SessionType.StructuralIdentifier.GamePlayFromHoldToPlay, true)
				onPlayButtonCallback(playButtonState2, data.reportExperienceLaunched)
				if data.onLaunched and playButtonState2 == PlayButtonStates.Playable then
					data.onLaunched()
				end
			end
		end,
		{
			data.shouldAttemptLaunch,
			data.onLaunched,
			playButtonState.playButtonState,
			roactService2,
			data.reportExperienceLaunched,
			onPlayButtonCallback,
		}
	)
	return nil
end

return HoldToPlayLoader