local GamePlayButton = script:FindFirstAncestor("GamePlayButton")

local OpenCentralOverlayForGameDetailsSquad = require(GamePlayButton.OpenCentralOverlayForGameDetailsSquad)
local PlayButtonStates = require(GamePlayButton.PlayButtonStates)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

return function(p, p2, p3, p4)
	local dispatch = useDispatch()

	return React.useCallback(function(guiObject)
		if GetFFlagIsSquadEnabled() and p2 == PlayButtonStates.PlayableWithParty then
			dispatch(
				OpenCentralOverlayForGameDetailsSquad(
					p,
					guiObject.AbsolutePosition,
					guiObject.AbsoluteSize,
					p3,
					p4
				)
			)
		end
	end, { dispatch, p, p3, p2, p4 })
end