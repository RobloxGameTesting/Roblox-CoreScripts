local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local Roact = dependencies.Roact
local Dash = dependencies.Dash

return Roact.createContext({ fireAnalyticsEvent = Dash.noop })