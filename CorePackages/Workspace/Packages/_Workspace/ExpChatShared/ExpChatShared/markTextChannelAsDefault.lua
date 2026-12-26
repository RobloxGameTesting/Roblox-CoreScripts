local parent = script.Parent
local EngineFeatureEnableTextChannelDisplayMode = require(parent.Flags.EngineFeatureEnableTextChannelDisplayMode)

local function markTextChannelAsDefault(p)
	if not EngineFeatureEnableTextChannelDisplayMode then
		return
	end

	p.IsDefaultTextChannel = true
end

return markTextChannelAsDefault