local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local View = Foundation.View

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local function EditorTopNav(props)
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()
	local creationFlowStrings = useCreationFlowStrings()
	local zIndex = props.zIndex or 1

	return React.createElement(React.Fragment, nil, {
		TopScrim = React.createElement(GradientBackdrop, {
			color3 = Color3.new(0, 0, 0),

			cornerRadius = UDim.new(0, tokens.Radius.Large),
			rotation = 90,
			size = UDim2.new(1, 0, 0, deviceInsets.top + tokens.Size.Size_2000 + tokens.Size.Size_1600),
			startingTransparency = 0.4,
			zIndex = zIndex,
		}),

		Nav = React.createElement(View, {
			tag = "row flex-x-between align-y-center position-top-center anchor-top-center size-full-0 auto-y",
			padding = {
				top = UDim.new(0, deviceInsets.top + tokens.Padding.Medium),
				left = UDim.new(0, deviceInsets.left + tokens.Padding.Medium),
				right = UDim.new(0, deviceInsets.right + tokens.Padding.Medium),
			},
			ZIndex = zIndex + 1,
		}, {
			BackButton = React.createElement(View, {
				LayoutOrder = 1,
				onActivated = props.onBack,
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.Background },
				tag = "auto-xy padding-small radius-circle",
				testId = props.backTestId,
			}, {
				BackIcon = React.createElement(Icon, {
					name = BuilderIcons.Icon.ChevronLargeLeft,
					size = Foundation.Enums.IconSize.Large,
					style = tokens.Color.Content.Emphasis,
				}),
			}),

			SaveButton = React.createElement(Button, {
				fillBehavior = Foundation.Enums.FillBehavior.Fit,
				LayoutOrder = 2,
				text = creationFlowStrings.GeneralCtaSave,
				variant = Foundation.Enums.ButtonVariant.Text,
				onActivated = props.onSave,
				size = Foundation.Enums.InputSize.Medium,
				testId = props.saveTestId,
			}),
		}),
	})
end

return EditorTopNav