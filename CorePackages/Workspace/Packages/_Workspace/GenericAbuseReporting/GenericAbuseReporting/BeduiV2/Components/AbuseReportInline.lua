local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useInExpFocusNavigationRefs = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useInExpFocusNavigationRefs)
local useScrollNavigationBindings = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useScrollNavigationBindings)

local AnimatePresence = Motion.AnimatePresence
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local AbuseReportTooltip = require(GenericAbuseReporting.BeduiV2.Components.AbuseReportTooltip)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local Feedback = require(GenericAbuseReporting.BeduiV2.Components.Feedback)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local SlideTransition = require(GenericAbuseReporting.BeduiV2.Components.SlideTransition)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local INLINE_LANDSCAPE_WIDTH = LayoutSlots.INLINE_LANDSCAPE_WIDTH

local function AbuseReportInline(props)
	local tokens = useTokens()
	local translateIntoString = useArTranslation().translateIntoString

	local abuseReportFlow = props.abuseReportFlow
	local config = abuseReportFlow.config
	local currentPageElement = abuseReportFlow.currentPageElement
	local pendingInlineAlert = abuseReportFlow.pendingInlineAlert

	local createElement = React.createElement

	local children

	if pendingInlineAlert then
		children = {
			Alert = React.createElement(Feedback, {
				severity = pendingInlineAlert.type,
				title = translateIntoString(pendingInlineAlert.title),
				subtitle = if pendingInlineAlert.subtitle then translateIntoString(pendingInlineAlert.subtitle) else nil,

				onClose = abuseReportFlow.dismissInlineAlert,

				bottomMargin = if props.shouldUseOverlaidControls then nil else tokens.Padding.Medium,
				maxWidth =
					if props.shouldUseOverlaidControls then INLINE_LANDSCAPE_WIDTH * tokens.Config.UI.Scale else nil,
				layoutOrder = 1,
			}),
		}
	else
		children = nil
	end

	local feedbackAlertElement = createElement(AnimatePresence, nil, children)

	local children2 = React.createElement(SlideTransition, {
		nodeContent = React.createElement(View, { tag = "col align-x-center size-full" }, {
			FeedbackAlertElement = feedbackAlertElement,
			PageContent = React.createElement(
				View,
				{ tag = "col fill size-full-0", LayoutOrder = 2 },
				currentPageElement
			),
		}),
		nodeId = abuseReportFlow.currentNodeId, nodeType = abuseReportFlow.currentNodeType,
		direction = abuseReportFlow.navigationDirection,
	})

	local isOpen, setIsOpen = React.useState(
		config.display.titleDisclosure and config.display.titleDisclosure.openByDefault or false
	)

	local callback = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})

	local ref = useScrollNavigationBindings()

	local callback2 = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local ref2 = useInExpFocusNavigationRefs(
		FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		callback2,
		isOpen,
		isOpen
	)

	local backButtonContainer = React.useMemo(function()
		return React.createElement(
			View,
			{
				tag = {
					["align-x-center auto-xy padding-y-small"] = true,
					["position-top-left anchor-top-left"] = props.shouldUseOverlaidControls,
				},
				LayoutOrder = 1,
			},
			React.createElement(
				View,
				{
					isDisabled = not abuseReportFlow.canGoBack,
					selection = { Selectable = abuseReportFlow.canGoBack },
					onActivated = abuseReportFlow.goBack,
					tag = "auto-xy padding-small radius-circle",
				},
				React.createElement(Icon, {
					name = IconName.ChevronLargeLeft,
					size = InputSize.Medium,
					style = {
						Transparency = if abuseReportFlow.canGoBack then 0 else 1,
					},
				})
			)
		)
	end, { abuseReportFlow.canGoBack, abuseReportFlow.goBack, props.shouldUseOverlaidControls })

	local abuseReportTooltipContainer = React.useMemo(
		function()
			if config.display.titleDisclosure then
				return (React.createElement(
					View,
					{
						tag = {
							["align-x-center auto-xy padding-y-small"] = true,
							["position-top-right anchor-top-right"] = props.shouldUseOverlaidControls,
						},
						LayoutOrder = 3,
						ZIndex = 2,
					},
					React.createElement(
						View,
						{
							onActivated = callback,
							tag = "auto-xy padding-small radius-circle",
						},
						React.createElement(
							AbuseReportTooltip,
							{
								tooltipTitle = config.display.titleDisclosure.tooltipTitle,
								tooltipText = config.display.titleDisclosure.tooltipText,
								buttonLabel = config.display.titleDisclosure.buttonLabel,
								isOpen = isOpen,
								onClose = callback,
								ref = ref2,
							},
							React.createElement(Icon, {
								name = IconName.CircleI,
								size = InputSize.Medium,
							})
						)
					)
				))
			end
			return nil
		end,
		{
			config.display.titleDisclosure,
			ref2,
			callback,
			isOpen,
			props.shouldUseOverlaidControls,
		}
	)

	return React.createElement(View, {
		tag = {
			["size-full"] = props.shouldUseOverlaidControls,
			["col size-full"] = not props.shouldUseOverlaidControls,
		},
		ref = ref,
	}, {
		TopControlsContainer = React.createElement(View, {
			tag = {
				["size-full"] = props.shouldUseOverlaidControls,
				["row flex-between size-full-0 auto-y"] = not props.shouldUseOverlaidControls,
			},
			LayoutOrder = 1,
		}, {
			BackButtonContainer = backButtonContainer,
			AbuseReportTooltipContainer = abuseReportTooltipContainer,
		}),
		Content = React.createElement(View, {
			tag = {
				["col gap-xlarge size-full"] = props.shouldUseOverlaidControls,
				["col fill size-full-0 margin-bottom-medium"] = not props.shouldUseOverlaidControls,
			},
			LayoutOrder = 2,
		}, children2),
	})
end

return React.memo(AbuseReportInline)