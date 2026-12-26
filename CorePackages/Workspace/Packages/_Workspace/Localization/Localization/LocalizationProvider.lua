local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent

local React = require(parent.React)
local LocalizationRoactContext = require(script.Parent.LocalizationRoactContext)

local function LocalizationProvider(props)
	return React.createElement(LocalizationRoactContext.Provider, { value = props.localization }, props.children)
end

return LocalizationProvider