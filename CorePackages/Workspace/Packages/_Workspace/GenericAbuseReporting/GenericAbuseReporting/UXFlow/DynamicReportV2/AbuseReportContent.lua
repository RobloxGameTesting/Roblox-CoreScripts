local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local FFlagEnableInlineSurveyOnUserReport = require(parent.SharedFlags).FFlagEnableInlineSurveyOnUserReport

local AbuseReportAnalyticsProvider = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext).AbuseReportAnalyticsProvider
local AbuseReportDialog = require(GenericAbuseReporting.BeduiV2.Components.AbuseReportDialog)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local ArTranslationProvider = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).ArTranslationProvider
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local LoaderContext = require(GenericAbuseReporting.BeduiV2.Loaders.LoaderContext)
local useAbuseSheetFlow = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.useAbuseSheetFlow)

local LayoutSlotsProvider = LayoutSlots.LayoutSlotsProvider
local LoaderProvider = LoaderContext.LoaderProvider
local sheetSlots = LayoutSlots.sheetSlots

local forwardRef = React.forwardRef(function(props, p)
	local abuseReportFlow = useAbuseSheetFlow(props.rawConfig, {
		abuseVector = props.abuseVector,
		analyticsTargetId = props.analyticsTargetId,
		onClose = props.onClose,
		open = props.open,
		onCustomSubmit = props.onCustomSubmit,
		clientActionHandlers = props.clientActionHandlers,
		onFinish = if FFlagEnableInlineSurveyOnUserReport then props.onFinish else nil,
	})

	React.useImperativeHandle(p, function()
		return {
			requestClose = function()
				if abuseReportFlow then
					abuseReportFlow.onClose()
				end
			end,
		}
	end, { abuseReportFlow })

	React.useEffect(function()
		if not abuseReportFlow then
			props.onResolveError()
		end
	end, { abuseReportFlow, props.onResolveError })

	if not abuseReportFlow then
		return nil
	end

	local children = React.createElement(AbuseReportDialog, {
		abuseVector = props.abuseVector,
		onClose = props.onClose,
		abuseReportFlow = abuseReportFlow,
		takeoverFocus = props.takeoverFocus,
	})

	return React.createElement(
		ArTranslationProvider,
		{ translations = abuseReportFlow.config.translations },
		React.createElement(
			AbuseReportAnalyticsProvider,
			{ analytics = abuseReportFlow.analytics },
			React.createElement(LoaderProvider, {
				loaders = {},
				open = props.open,
			}, React.createElement(LayoutSlotsProvider, { slots = sheetSlots }, children))
		)
	)
end)

return forwardRef