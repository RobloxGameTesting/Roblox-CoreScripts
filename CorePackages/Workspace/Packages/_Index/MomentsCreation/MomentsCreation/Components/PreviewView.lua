local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local View = Foundation.View

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens

local Constants = require(MomentsCreation.Constants)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local function PreviewView(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()

	local publishingCtaReturn = creationFlowStrings.PublishingCtaReturn

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "align-x-center size-full-0 auto-y",
		padding = {
			top = UDim.new(0, tokens.Padding.Large),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Large)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		SizeConstraint = React.createElement(View, {
			sizeConstraint = { MaxSize = Constants.BottomBarSizeConstraint },
			tag = "row align-x-center gap-small size-full-0 auto-y",
		}, {
			ContinueButton = React.createElement(Button, {
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				LayoutOrder = 1,
				onActivated = props.onContinueCallback,
				size = InputSize.Medium,
				text = creationFlowStrings.PublishingCtaContinue,
				variant = ButtonVariant.Emphasis,
				width = UDim.new(0.5, 0),
			}),

			ReturnToGalleryButton = if props.onReturnToGalleryCallback
				then React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fill,
					LayoutOrder = 2,
					text = publishingCtaReturn,
					variant = ButtonVariant.Standard,
					width = UDim.new(0.5, 0),
					onActivated = props.onReturnToGalleryCallback,
					size = InputSize.Medium,
				})
				else nil,
		}),
	})
end

return PreviewView