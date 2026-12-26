local Foundation = script:FindFirstAncestor("Foundation")
local Constants = require(Foundation.Constants)
local Types = require(Foundation.Components.Types)

return function(p, flag: boolean?)
	if not flag then
		return p
	end
	return {
		Color3 = p.Color3,
		Transparency = 1 - (1 - (p.Transparency or 0)) * Constants.DISABLED_TRANSPARENCY,
	}
end