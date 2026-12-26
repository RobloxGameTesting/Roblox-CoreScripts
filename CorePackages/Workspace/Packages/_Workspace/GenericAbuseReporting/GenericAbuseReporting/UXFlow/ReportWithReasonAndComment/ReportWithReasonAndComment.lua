local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)

local Frame = require(GenericAbuseReporting.Common.Frame)
local SimpleSubmitDialog = require(GenericAbuseReporting.Dialogs.SimpleSubmitDialog)
local DefaultLocalizationKeys = require(GenericAbuseReporting.LocalizationKeys.DefaultLocalizationKeys)

local OnFormLoaded = require(GenericAbuseReporting.Analytics.Actions.OnFormLoaded)
local useAnalyticsSubmitDispatch = require(GenericAbuseReporting.Analytics.useAnalyticsSubmitDispatch)
local useAnalyticsDispatch = require(GenericAbuseReporting.Analytics.useAnalyticsDispatch)

local function ReportWithReasonAndComment(props)
	local analyticsSubmitDispatch = useAnalyticsSubmitDispatch()
	local analyticsDispatch = useAnalyticsDispatch()
	local hasPreviousSteps = props.onCloseProps and props.onCloseProps.hasPreviousSteps

	if props.localizationKeys then
		props.localizationKeys.formTitle = props.localizationKeys.formTitle or DefaultLocalizationKeys.formTitle
		props.localizationKeys.formSubmit = props.localizationKeys.formSubmit or DefaultLocalizationKeys.formSubmit
	end

	React.useEffect(function()
		analyticsDispatch(OnFormLoaded({
			context = props.analyticsContext,
			place_id = game.PlaceId,
			accumulated_time_ms = workspace:GetServerTimeNow() * 1000,
		}))
	end, { analyticsDispatch, props.analyticsContext })

	local onSubmit = React.useCallback(function(a: string, b: string)
		local v
		if props.onSubmitProps.hasNextSteps then
			v = props.onSubmitProps.onProceedToNextStep(a, b)
		else
			v = props.onSubmitProps.onSubmit(a, b)
		end
		if v and not props.onSubmitProps.hasNextSteps then
			analyticsSubmitDispatch("Submit")
		end
	end, { analyticsSubmitDispatch, props.onSubmitProps })

	local onAbandon = React.useCallback(function()
		if props.onCloseProps then
			if props.onCloseProps.hasPreviousSteps then
				props.onCloseProps.onBackToPreviousStep()
			else
				props.onCloseProps.onAbandon()
				analyticsSubmitDispatch("Abandon")
			end
		else
			analyticsSubmitDispatch("Abandon")
		end
	end, { analyticsSubmitDispatch, props.onCloseProps })

	return React.createElement(Frame, { Size = UDim2.fromScale(1, 1) }, {
		submitDialog = React.createElement(SimpleSubmitDialog, {
			topCustomComponent = props.topCustomComponent,
			footerContent = props.footerContent,
			localizationKeys = props.localizationKeys,
			reportCategories = props.reportCategories,
			reportCategoryDefaultKey = props.reportCategoryDefaultKey,
			onSubmit = onSubmit,
			onAbandon = onAbandon,
			isDisabled = props.isDisabled,
			isReportCategoryReadonly = props.isReportCategoryReadonly,
			useBackButton = hasPreviousSteps,
			scaleDialog = props.scaleDialog,
			isCentered = props.isCentered,
		}),
	})
end

return ReportWithReasonAndComment