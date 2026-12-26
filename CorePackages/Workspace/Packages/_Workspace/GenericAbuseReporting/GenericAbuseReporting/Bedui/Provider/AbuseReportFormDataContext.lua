local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)

local FFlagAddThumbnailSelectorReport = require(parent.SharedFlags).FFlagAddThumbnailSelectorReport

return React.createContext({
	custom = if FFlagAddThumbnailSelectorReport then {} else nil,
	formData = {},
	updateForm = function(_: string, _: string) end,
	additionalReportTags = if FFlagAddThumbnailSelectorReport then {} else nil,
	updateAdditionalReportTags = if FFlagAddThumbnailSelectorReport then function(_: string, _) end else nil,
})