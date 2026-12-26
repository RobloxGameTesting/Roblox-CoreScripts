local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)

local AnalyticsProvider = require(GenericAbuseReporting.Analytics.AnalyticsProvider)
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider
local LocalizationKeysProvider = require(GenericAbuseReporting.LocalizationKeys.LocalizationKeysProvider)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local ReportWithReasonAndComment = require(script.Parent.ReportWithReasonAndComment)
local ReportCompleteDialog = require(GenericAbuseReporting.Dialogs.ReportCompleteDialog)
local ReportFailedDialog = require(GenericAbuseReporting.Dialogs.ReportFailedDialog)

local submitAnalytics = require(GenericAbuseReporting.Analytics.submitAnalytics)
local useActiveDialog = require(script.Parent.useActiveDialog)

local _ = {
	Form = "Form",
	Complete = "Complete",
	Error = "Error",
}

local function AREntrypoint(props)
	local activeDialog, fn = useActiveDialog()

	local callback = React.useCallback(function(a: string, b: string)
		local v
		if props.onSubmitProps.hasNextSteps then
			v = props.onSubmitProps.onProceedToNextStep(a, b)
		else
			v = props.onSubmitProps.onSubmit(a, b)
		end
		if v then
			fn("Complete")
		else
			fn("Error")
		end
		return v
	end, { props.onSubmitProps })

	local onDismiss = React.useCallback(function()
		fn("Form")
	end, {})

	local onDismiss2 = React.useCallback(function()
		if props.onComplete then
			props.onComplete()
		end
	end, { props.onComplete })

	return React.createElement(layerCollectorProvider, {}, {
		FoundationProvider = React.createElement(FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
		}, {
			analytics = React.createElement(AnalyticsProvider, {
				onBeforeSubmitAnalytics = props.onBeforeSubmitAnalytics,
				onSubmitAnalytics = props.onSubmitAnalytics,
			}, {
				localizationKeys = React.createElement(
					LocalizationKeysProvider,
					{ localizationKeys = props.localizationKeys },
					{
						submitDialog = activeDialog == "Form" and React.createElement(ReportWithReasonAndComment, {
							analyticsContext = props.analyticsContext,
							topCustomComponent = props.topCustomComponent,
							footerContent = props.footerContent,
							reportCategories = props.reportCategories,
							onCloseProps = props.onCloseProps,
							onSubmitProps = if props.onSubmitProps.hasNextSteps
								then {
									hasNextSteps = props.onSubmitProps.hasNextSteps,
									onProceedToNextStep = callback,
								}
								else {
									hasNextSteps = props.onSubmitProps.hasNextSteps,
									onSubmit = callback,
								},
							reportCategoryDefaultKey = props.reportCategoryDefaultKey,
							isDisabled = props.isDisabled,
							isReportCategoryReadonly = props.isReportCategoryReadonly,
							scaleDialog = props.scaleDialog,
							isCentered = props.isCentered,
						}),
						completeDialog = activeDialog == "Complete" and React.createElement(ReportCompleteDialog, {
							onDismiss = onDismiss2,
							isCentered = props.isCentered,
						}),
						errorDialog = activeDialog == "Error" and React.createElement(ReportFailedDialog, {
							onDismiss = onDismiss,
							isCentered = props.isCentered,
						}),
					}
				),
			}),
		}),
	})
end

return AREntrypoint