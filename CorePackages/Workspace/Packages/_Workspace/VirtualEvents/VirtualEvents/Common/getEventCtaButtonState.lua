local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GamePlayButton = require(VirtualEvents.Parent.GamePlayButton)
local PlayButtonStates = GamePlayButton.PlayButtonStates

local function getEventCtaButtonState(p)
	local isPlayable = p.playButtonState == PlayButtonStates.Playable
		or p.playButtonState == PlayButtonStates.PlayableWithParty
	return {
		isJoinEventDisabled = not isPlayable,

		isRsvpDisabled = not (p.playabilityStatus and p.playabilityStatus.isPlayable),
	}
end

return getEventCtaButtonState