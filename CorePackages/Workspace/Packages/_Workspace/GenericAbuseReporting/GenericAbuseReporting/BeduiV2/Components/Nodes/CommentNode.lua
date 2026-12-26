local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local TextArea = Foundation.TextArea

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local Eyebrow = require(GenericAbuseReporting.BeduiV2.Components.Eyebrow)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local getCodePointLength = require(GenericAbuseReporting.BeduiV2.Utils.getCodePointLength)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useLayoutSlots = LayoutSlots.useLayoutSlots

local function CommentNode(props)
	local text, setText = React.useBinding(props.initialValue or "")
	local hasError, setHasError = React.useState(false)
	local mergeTranslationParams = translate.mergeTranslationParams
	local translateIntoString = useArTranslation().translateIntoString
	local sendEvent = useAbuseReportAnalytics().sendEvent
	local ref = React.useRef(false)

	local layoutSlots = useLayoutSlots()
	local title = layoutSlots.Title
	local layout = layoutSlots.Layout

	local onChanged = React.useCallback(function(p: string)
		setText(p)
		if props.maxLength then
			local flag = getCodePointLength(p) > props.maxLength
			setHasError(flag)
			if flag then
				ref.current = true
			end
		end
	end, { props.maxLength })

	local onActivated = React.useCallback(
		function()
			sendEvent({
				sub_event_type = TelemetryEventType.CommentInput,
				comment_input_detail = {
					comment_length = getCodePointLength(text:getValue()),
					has_initial_value = props.initialValue ~= nil and props.initialValue ~= "",
					did_modify_initial = props.initialValue ~= nil and text:getValue() ~= props.initialValue,
					hit_character_limit = ref.current,
					max_length = props.maxLength or 0,
				},
			})
			if props.onNext then
				props.onNext(text:getValue())
			end
		end,
		{
			text,
			props.onNext,
			sendEvent,
			props.initialValue,
			props.maxLength,
		}
	)

	local callback = React.useCallback(function(p: string)
		if props.helperText and props.maxLength and mergeTranslationParams then
			return translateIntoString(mergeTranslationParams(props.helperText, {
				currentLength = tostring(getCodePointLength(p)),
				maxLength = tostring(props.maxLength),
			}))
		end
		if props.helperText then
			return translateIntoString(props.helperText)
		end
		return nil
	end, { props.helperText, props.maxLength })

	local children = {
		Eyebrow = React.createElement(Eyebrow, {
			eyebrow = props.eyebrow,
			layoutOrder = 0,
		}),
		Title = React.createElement(title, {
			input = props.title,
			subtitle = props.subtitle,
			layoutOrder = 1,
		}),
		TextArea = React.createElement(TextArea, {
			text = text,
			hint = if props.helperText
				then text:map(function(value)
					return callback(value)
				end)
				else nil,
			numLines = 6,

			onChanged = onChanged,
			label = if props.textAreaLabel then translateIntoString(props.textAreaLabel) else "",
			placeholder = translateIntoString(props.placeholder or ""),
			hasError = hasError,
			width = UDim.new(1, 0),
			LayoutOrder = 2,
		}),
		Footer = if props.footerItems
			then React.createElement(Footer, {
				footerItems = props.footerItems,
				additionalTag = "padding-top-medium",
				layoutOrder = 3,
			})
			else nil,
	}

	local actions
	if props.onNext then
		actions = React.createElement(Button, {
			text = translateIntoString(props.nextButtonText or ""),
			variant = ButtonVariant.Emphasis,
			fillBehavior = FillBehavior.Fill,
			isLoading = props.isSubmitting,
			isDisabled = props.isSubmitting or hasError,
			onActivated = onActivated,
		})
	end

	return React.createElement(layout, {
		body = React.createElement(React.Fragment, nil, children),
		actions = actions,
	})
end

return React.memo(CommentNode)