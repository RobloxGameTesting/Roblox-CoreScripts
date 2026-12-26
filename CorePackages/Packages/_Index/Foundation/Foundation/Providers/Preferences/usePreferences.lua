local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent

local PreferencesContext = require(parent.PreferencesContext)

local React = require(foundationParent.React)

local function usePreferences()
	local preferences = React.useContext(PreferencesContext)
	return preferences
end

return usePreferences