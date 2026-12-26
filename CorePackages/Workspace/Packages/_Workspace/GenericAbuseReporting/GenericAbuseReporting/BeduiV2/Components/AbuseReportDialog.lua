local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local IconButton = Foundation.IconButton
local InputSize = Foundation.Enums.InputSize
local Sheet = Foundation.Sheet
local View = Foundation.View

local AbuseReportTooltip = require(GenericAbuseReporting.BeduiV2.Components.AbuseReportTooltip)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local useFocusNavigationRefs = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useFocusNavigationRefs)

local function fn(p)
	local abuseReportFlow = p.abuseReportFlow
	local config = abuseReportFlow.config
	local currentPageElement = abuseReportFlow.currentPageElement
	local canGoBack = abuseReportFlow.canGoBack

	local isOpen, setIsOpen = React.useState(
		config.display.titleDisclosure and config.display.titleDisclosure.openByDefault or false
	)

	local ref = useFocusNavigationRefs(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, function()
		setIsOpen(false)
	end)

	React.useEffect(function()
		if isOpen then
			p.takeoverFocus(true)
		else
			p.takeoverFocus(false)
		end
	end, { p.takeoverFocus, isOpen })

	local callback = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})

	return React.createElement(React.Fragment, nil, {
		Header = React.createElement(
			Sheet.Header,
			nil,
			React.createElement(
				View,
				{ tag = "row flex-between align-y-center gap-small size-full-0 auto-y" },
				{
					React.createElement(
						View,
						{ tag = "row align-y-center gap-small auto-xy" },
						{
							BackIcon = if canGoBack
								then React.createElement(IconButton, {
									size = InputSize.Medium,
									icon = Foundation.Enums.IconName.ChevronLargeLeft,
									variant = ButtonVariant.Utility,
									onActivated = abuseReportFlow.goBack,
									LayoutOrder = 1,
								})
								else nil,
						}
					),

					AbuseReportTooltip = if config.display.titleDisclosure
						then React.createElement(
							AbuseReportTooltip,
							{
								tooltipTitle = config.display.titleDisclosure.tooltipTitle,
								tooltipText = config.display.titleDisclosure.tooltipText,
								buttonLabel = config.display.titleDisclosure.buttonLabel,
								layoutOrder = 3,
								isOpen = isOpen,
								onClose = callback,
								ref = ref,
							},
							React.createElement(IconButton, {
								size = InputSize.Medium,
								icon = Foundation.Enums.IconName.CircleI,
								variant = ButtonVariant.Utility,
								onActivated = callback,
								LayoutOrder = 3,
							})
						)
						else nil,
				}
			)
		),

		Content = currentPageElement,
	})
end

return React.memo(fn)