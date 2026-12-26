local parent = script.Parent.Parent
local SetAliasAnalyticsContext = require(script.Parent.SetAliasAnalyticsContext)
local dependencies = require(parent.dependencies)
local React = dependencies.React

local function useAnalytics()
	return React.useContext(SetAliasAnalyticsContext)
end

return useAnalytics