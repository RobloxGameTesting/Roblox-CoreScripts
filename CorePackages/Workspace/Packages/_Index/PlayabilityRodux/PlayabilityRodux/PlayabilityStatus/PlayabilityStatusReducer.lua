local PlayabilityRodux = script:FindFirstAncestor("PlayabilityRodux")
local parent = PlayabilityRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local SetPlayabilityStatus = require(PlayabilityRodux.PlayabilityStatus.SetPlayabilityStatus)

return function(options, p)
	options = options or {}

	if p.type == SetPlayabilityStatus.name then
		options = Immutable.JoinDictionaries(options, p.playabilityStatus)
	end

	return options
end