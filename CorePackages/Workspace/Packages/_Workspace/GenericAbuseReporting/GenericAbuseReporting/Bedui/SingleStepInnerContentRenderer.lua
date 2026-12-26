local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local BeduiAnalytics = require(GenericAbuseReporting.Bedui.Utils.BeduiAnalytics)
local ComponentType = AbuseReportBeduiTypes.ComponentType
local Dropdown = require(GenericAbuseReporting.Bedui.Components.Dropdown)
local FreeComment = require(GenericAbuseReporting.Bedui.Components.FreeComment)
local Paragraph = require(GenericAbuseReporting.Bedui.Components.Paragraph)
local Selector = require(GenericAbuseReporting.Bedui.Components.Selector)
local sendAnalyticsEvent = BeduiAnalytics.sendAnalyticsEvent
local TelemetryEventType = BeduiAnalytics.TelemetryEventType
local useAnalyticsContext = require(GenericAbuseReporting.Bedui.Provider.useAnalyticsContext)
local WebViewLink = require(GenericAbuseReporting.Bedui.Components.WebViewLink)

local FFlagAddThumbnailSelectorReport = require(parent.SharedFlags).FFlagAddThumbnailSelectorReport

local function SingleStepInnerContentRenderer(props)
	local context = useAnalyticsContext()

	local children = React.useMemo(function()
		if props.contentConfig == nil then
			return {}
		end

		local children = {}
		if props.contentConfig.type == "configurableComponentList" then
			for layoutOrder, component in ipairs(props.contentConfig.configurableComponentList.components) do
				if component.componentType == ComponentType.Dropdown then
					children[`{component.componentType}{layoutOrder}`] = React.createElement(Dropdown, {
						component = component,
						isErrorState = component.formDataKey ~= nil
							and table.find(props.formDataKeysWithError, component.formDataKey) ~= nil,
						layoutOrder = layoutOrder,
					})
				elseif component.componentType == ComponentType.FreeComment then
					children[`{component.componentType}{layoutOrder}`] = React.createElement(FreeComment, {
						component = component,
						isErrorState = component.formDataKey ~= nil
							and table.find(props.formDataKeysWithError, component.formDataKey) ~= nil,
						layoutOrder = layoutOrder,
					})
				elseif component.componentType == ComponentType.Paragraph then
					children[`{component.componentType}{layoutOrder}`] = React.createElement(Paragraph, {
						component = component,
						layoutOrder = layoutOrder,
					})
				elseif component.componentType == ComponentType.WebViewLink then
					children[`{component.componentType}{layoutOrder}`] = React.createElement(WebViewLink, {
						component = component,
						layoutOrder = layoutOrder,
					})
				elseif FFlagAddThumbnailSelectorReport and component.componentType == ComponentType.Selector then
					children[`{component.componentType}{layoutOrder}`] = React.createElement(Selector, {
						abuseVector = context.abuseVector,
						component = component,
						isErrorState = component.formDataKey ~= nil
							and table.find(props.formDataKeysWithError, component.formDataKey) ~= nil,
						layoutOrder = layoutOrder,
					})
				else
					sendAnalyticsEvent({
						eventType = TelemetryEventType.Error,
						context = context,
						meta = {
							error = `SingleStepInnerContentRenderer - Unsupported component type: {component.componentType}`,
						},
					})
				end
			end
			return children
		end
		return {}
	end, { props.contentConfig, props.formDataKeysWithError, sendAnalyticsEvent, context })

	return React.createElement(
		View,
		{ tag = "size-full-0 auto-y col gap-xxlarge" },
		children
	)
end

return React.memo(SingleStepInnerContentRenderer)