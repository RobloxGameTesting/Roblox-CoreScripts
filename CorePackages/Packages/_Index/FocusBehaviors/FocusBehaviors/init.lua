local parent = script.Parent
local FocusNavigation = require(parent.FocusNavigation)

local composeFocusBehaviors = require(script.composeFocusBehaviors)

local function defaultDescendantBehavior(p) -- 1 equivalent call inferred from this helper
	return {
		getTargets = function()
			return if p then { p } else {}
		end,
	}
end

local function mostRecentDescendantBehavior()
	local v

	return {
		onDescendantFocusChanged = function(p)
			v = p or v
		end,
		getTargets = function()
			return if v then { v } else {}
		end,
	}
end

local function mostRecentDescendantOrDefaultBehavior(p)
	return composeFocusBehaviors(mostRecentDescendantBehavior(), defaultDescendantBehavior(p)) -- inferred equivalent call
end

return {
	default = defaultDescendantBehavior,
	mostRecent = mostRecentDescendantBehavior,
	mostRecentOrDefault = mostRecentDescendantOrDefaultBehavior,
	composeFocusBehaviors = composeFocusBehaviors,
}