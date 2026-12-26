local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local React = require(parent.React)

local IconVariant = BuilderIcons.IconVariant
local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local StateLayerMode = require(Foundation.Enums.StateLayerMode)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { testId = "--foundation-snackbar" }

local value = { colorNamespace = ColorNamespace.Inverse }

local function Snackbar(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local v2 = result.icon and result.icon ~= ""
	local flag = result.action ~= nil and result.action.text ~= ""
	local autoypaddingrightsmall = flag or result.onClose ~= nil
	local paddingleftmedium = v2 or autoypaddingrightsmall

	local scaledValue = useScaledValue(371)
	local scaledValue2 = useScaledValue(if v2 then 304 else 272)
	local icon
	if typeof(result.icon) == "string" then
		icon = {
			name = result.icon,
			variant = IconVariant.Regular,
		}
	else
		icon = result.icon
	end
	local fontSize = tokens.Typography.CaptionLarge.FontSize
	local lineHeight = tokens.Typography.CaptionLarge.LineHeight
	local y = fontSize * lineHeight * 2
	local action = result.action

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = if autoypaddingrightsmall then UDim2.fromOffset(scaledValue, 0) else UDim2.fromOffset(0, 0),
			sizeConstraint = if autoypaddingrightsmall
				then nil
				else {
					MinSize = Vector2.new(0, 0),
					MaxSize = Vector2.new(scaledValue2, math.huge),
				},
			tag = {
				["row align-y-center gap-large padding-y-xsmall radius-medium bg-system-contrast"] = true,
				["padding-left-large"] = not paddingleftmedium,
				["padding-left-medium"] = paddingleftmedium,
				["auto-xy padding-right-large"] = not autoypaddingrightsmall,
				["auto-y padding-right-small"] = autoypaddingrightsmall,
			},
			ref = ref,
		}),
		React.createElement(PresentationContext.Provider, { value = value }, {
			Content = React.createElement(View, {
				LayoutOrder = 1,
				tag = "row align-y-center fill gap-small auto-xy padding-y-small",
				testId = `{result.testId}--content`,
			}, {
				Icon = if v2
					then React.createElement(
						Icon,
						Dash.join(icon, {
							style = tokens.Inverse.Content.Emphasis,
							LayoutOrder = 1,
							testId = `{result.testId}--icon`,
						})
					)
					else nil,

				Title = React.createElement(Text, {
					LayoutOrder = 2,
					Text = result.title,
					sizeConstraint = {
						MinSize = Vector2.new(0, 0),
						MaxSize = Vector2.new(math.huge, y),
					},
					tag = "fill auto-xy text-caption-large text-wrap text-align-x-left text-truncate-split content-inverse-emphasis",
					testId = `{result.testId}--title`,
				}),
			}),

			Buttons = if autoypaddingrightsmall
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = "row align-y-center gap-xsmall auto-xy",
					testId = `{result.testId}--buttons`,
				}, {
					Action = if flag
						then React.createElement(Text, {
							LayoutOrder = 1,
							onActivated = action.onActivated,
							stateLayer = { mode = StateLayerMode.Inverse },
							Text = action.text,
							tag = "auto-xy padding-small text-label-medium radius-medium content-inverse-link",
							testId = `{result.testId}--action`,
						})
						else nil,

					CloseAffordance = if result.onClose ~= nil
						then (if Flags.FoundationDeprecateCloseAffordance then React.createElement(ActionAffordance, {
							LayoutOrder = 2,
							onActivated = result.onClose,
							action = ActionAffordanceAction.Dismiss,
							size = InputSize.Small,
							variant = ActionAffordanceVariant.Utility,
							testId = `{result.testId}--close-affordance`,
						}) else React.createElement(CloseAffordance, {
							LayoutOrder = 2,
							onActivated = result.onClose,
							size = InputSize.Small,
							variant = CloseAffordanceVariant.Utility,
							testId = `{result.testId}--close-affordance`,
						}))
						else nil,
				})
				else nil,
		})
	)
end

return React.memo(React.forwardRef(Snackbar))