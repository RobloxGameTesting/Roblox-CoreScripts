local parent = script:FindFirstAncestor("VirtualCursorModular").Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagVirtualCursorInputSink = SharedFlags.FFlagVirtualCursorInputSink
local inputSinkDefault = game:GetEngineFeature("InputSinkDefault")

local function isInputSinkRolloutEnabled(rolloutState)
	assert(
		FFlagVirtualCursorInputSink,
		"isInputSinkRolloutEnabled should only be called when VirtualCursorInputSink is enabled"
	)

	return rolloutState == Enum.RolloutState.Enabled or inputSinkDefault and rolloutState == Enum.RolloutState.Default
end

return isInputSinkRolloutEnabled