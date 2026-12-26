local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppSessionService = require(parent.RoactServiceTags).AppSessionService

local GamePlayButton = require(parent.GamePlayButton)
local PlayButtonStates = GamePlayButton.PlayButtonStates
local usePlayButtonState = GamePlayButton.usePlayButtonState
local useOnPlayButtonCallback = GamePlayButton.useOnPlayButtonCallback

local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType

local function InstantPlayLauncher(data)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppSessionService)
	local playButtonState = usePlayButtonState(roactService, data.universeId, nil, true)
	local ref = React.useRef(false)

	local result = React.useMemo(function()
		return { launchData = data.launchData }
	end, { data.launchData })

	local onPlayButtonCallback = useOnPlayButtonCallback(
		data.universeId,
		data.referralSource,
		data.eventContext,
		nil,
		data.launchSource,
		result,
		data.placeId
	)

	React.useEffect(
		function()
			if ref.current or playButtonState.playButtonState == PlayButtonStates.Loading then
				return
			end

			ref.current = true
			if playButtonState.playButtonState == PlayButtonStates.Playable then
				SetGamePlaySession(roactService2, SessionType.StructuralIdentifier.GamePlayFromInstantPlay, true)
				onPlayButtonCallback(playButtonState.playButtonState, data.reportExperienceLaunched)
			else
				data.openGameDetails()
			end

			data.onLaunchAttemptCompleted()
		end,
		{
			onPlayButtonCallback,
			playButtonState.playButtonState,
			roactService2,
			data.openGameDetails,
			data.onLaunchAttemptCompleted,
			data.reportExperienceLaunched,
		}
	)

	return nil
end

return InstantPlayLauncher