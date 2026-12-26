local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local Dash = dependencies.Dash
local React = dependencies.React

return React.createContext({ fireAnalyticsEvent = Dash.noop })