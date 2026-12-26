local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

return React.createContext({ fireAnalyticsEvent = Dash.noop })