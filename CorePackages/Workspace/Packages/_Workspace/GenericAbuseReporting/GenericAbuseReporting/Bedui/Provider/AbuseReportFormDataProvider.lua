local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseReportFormDataContext = require(GenericAbuseReporting.Bedui.Provider.AbuseReportFormDataContext)

local FFlagAddThumbnailSelectorReport = require(parent.SharedFlags).FFlagAddThumbnailSelectorReport

local function AbuseReportFormDataProvider(props)
	local formData, setFormData = React.useState({})
	local state, setState = React.useState({})

	local updateForm = React.useCallback(function(key: string, p: string)
		setFormData(function(p2)
			local clone = table.clone(p2)
			clone[key] = p
			return clone
		end)
	end, {})

	local callback = React.useCallback(function(key: string, p)
		setState(function(p2)
			local clone = table.clone(p2)
			clone[key] = p
			return clone
		end)
	end, {})

	return React.createElement(AbuseReportFormDataContext.Provider, {
		value = {
			formData = formData,
			updateForm = updateForm,
			custom = props.custom,
			additionalReportTags = if FFlagAddThumbnailSelectorReport then state else nil,
			updateAdditionalReportTags = if FFlagAddThumbnailSelectorReport then callback else nil,
		},
	}, props.children)
end

return AbuseReportFormDataProvider