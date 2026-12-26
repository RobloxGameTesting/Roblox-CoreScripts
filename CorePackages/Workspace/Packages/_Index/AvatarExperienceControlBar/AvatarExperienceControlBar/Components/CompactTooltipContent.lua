local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local selection = { Selectable = false }
local navigateBacks = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function CompactTooltipContent(props)
	local tokens = Foundation.Hooks.useTokens()
	local scaledValue = Foundation.Hooks.useScaledValue(296)
	local hasOnDismiss = props.onDismiss ~= nil
	local size_800 = if hasOnDismiss then tokens.Size.Size_800 else 0
	local xSmall = if hasOnDismiss then tokens.Gap.XSmall else 0
	local x = scaledValue - tokens.Padding.Medium * 2 - size_800 - xSmall
	local sizeConstraint = React.useMemo(function()
		return { MaxSize = Vector2.new(x, math.huge) }
	end, { x })
	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					if props.onDismiss then
						props.onDismiss()
						object:cancel()
					end
				end),
			},
		}
	end, { props.onDismiss })
	local eventMap = ReactFocusNavigation.useEventMap(navigateBacks)
	local ref = ReactFocusNavigation.useEventHandlerMap(result, eventMap)

	return React.createElement(Foundation.View, {
		ref = ref,
		selectionGroup = false,
		selection = selection,
		tag = "row align-y-center gap-xsmall auto-xy padding-medium",
		testId = "--control-bar-compact-tooltip",
	}, {
		Body = React.createElement(Foundation.Text, {
			LayoutOrder = 1,
			Text = props.bodyText,
			tag = "auto-xy text-body-medium text-wrap text-align-x-left content-inverse-default",
			sizeConstraint = sizeConstraint,
		}),
		CloseSlot = if hasOnDismiss
			then React.createElement(Foundation.View, {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(size_800, tokens.Size.Size_500 + tokens.Size.Size_50),
			}, {
				Close = React.createElement(Foundation.View, {
					onActivated = props.onDismiss,
					tag = "position-center-center anchor-center-center size-800-800 radius-medium",
					stateLayer = { mode = Foundation.Enums.StateLayerMode.Inverse },
					selection = { Selectable = true },
					testId = "--control-bar-tooltip-close",
				}, {
					Icon = React.createElement(Foundation.Icon, {
						name = Foundation.Enums.IconName.X,
						size = Foundation.Enums.IconSize.Medium,
						style = tokens.Inverse.Content.Emphasis,
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
					}),
				}),
			})
			else nil,
	})
end

return CompactTooltipContent