local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)
local AnalyticsProvider = require(GenericAbuseReporting.Analytics.AnalyticsProvider)
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider
local LocalizationKeysProvider = require(GenericAbuseReporting.LocalizationKeys.LocalizationKeysProvider)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local DualDropdownReport = require(script.Parent.DualDropdownReport)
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

	local callback = React.useCallback(function(p: string, p2: string, p3: string)
		local v
		if props.onSubmitProps.hasNextSteps then
			v = props.onSubmitProps.onProceedToNextStep(p, p2, p3)
		else
			v = props.onSubmitProps.onSubmit(p, p2, p3)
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
		FoundationProvider = React.createElement(
			FoundationProvider,
			{ colorMode = "Dark" },
			{
				analytics = React.createElement(AnalyticsProvider, {
					onBeforeSubmitAnalytics = props.onBeforeSubmitAnalytics,
					onSubmitAnalytics = props.onSubmitAnalytics,
				}, {
					localizationKeys = React.createElement(
						LocalizationKeysProvider,
						{ localizationKeys = props.localizationKeys },
						{
							submitDialog = activeDialog == "Form" and React.createElement(DualDropdownReport, {
								analyticsContext = props.analyticsContext,
								reportProblems = props.reportProblems,
								reportSurfaces = props.reportSurfaces,
								onSubmitProps = if props.onSubmitProps.hasNextSteps
									then {
										hasNextSteps = props.onSubmitProps.hasNextSteps,
										onProceedToNextStep = callback,
									}
									else { hasNextSteps = props.onSubmitProps.hasNextSteps, onSubmit = callback },
								onCloseProps = props.onCloseProps,
							}),
							completeDialog = activeDialog == "Complete"
								and React.createElement(ReportCompleteDialog, {
									onDismiss = onDismiss2,
								}),
							errorDialog = activeDialog == "Error"
								and React.createElement(ReportFailedDialog, {
									onDismiss = onDismiss,
								}),
						}
					),
				}),
			}
		),
	})
end

return AREntrypoint