local parent = script.Parent.Parent
local parent2 = parent.Parent

local Dash = require(parent2.Dash)
local React = require(parent2.React)

return React.createContext({
	fireAnalyticsEvent = Dash.noop,
	chromeEnabled = nil,
	openGallery = nil,
})