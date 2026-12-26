local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local React = dependencies.React
local ContactImporterAnalyticsContext = require(script.Parent.ContactImporterAnalyticsContext)

local function useAnalytics()
	return React.useContext(ContactImporterAnalyticsContext)
end

return useAnalytics