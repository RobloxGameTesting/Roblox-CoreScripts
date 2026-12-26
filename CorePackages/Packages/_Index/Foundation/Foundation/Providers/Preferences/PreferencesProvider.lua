local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local React = require(foundationParent.React)

local PreferencesContext = require(parent.PreferencesContext)

local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	preferredTextSize = Enum.PreferredTextSize.Medium,
	preferredTransparency = 1,
	reducedMotion = false,
	scale = 1,
}

local function PreferencesProvider(props)
	local value = React.useMemo(
		function()
			return withDefaults({
				preferredTextSize = props.preferredTextSize,
				preferredTransparency = props.preferredTransparency,
				reducedMotion = props.reducedMotion,
			}, options)
		end,
		{
			props.preferredTextSize,
			props.preferredTransparency,
			props.reducedMotion,
		}
	)

	return React.createElement(PreferencesContext.Provider, { value = value }, props.children)
end

return PreferencesProvider