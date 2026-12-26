-- 4 of 4 functions are the same as in FocusBehaviors 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local FocusNavigation = require(Packages.FocusNavigation)

local function composeFocusBehaviors(...)
	local behaviors = { ... }
	return {
		onDescendantFocusChanged = function(new)
			for _, behavior in behaviors do
				if behavior.onDescendantFocusChanged then
					behavior.onDescendantFocusChanged(new)
				end
			end
		end,
		getTargets = function()
			local targets = {}
			for _, behavior in behaviors do
				local behaviorTargets = behavior.getTargets()
				for _, behaviorTarget in behaviorTargets do
					table.insert(targets, behaviorTarget)
				end
			end
			return targets
		end,
	}
end

return composeFocusBehaviors