local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local FormFactor = MomentsCommon.Enums.FormFactor
local Constants = require(Moments.Constants)
local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local options = {
	title = "Feature.Moments.Label.HowToUseCaptureTitle",
	step1 = "Feature.Moments.Description.HowToCaptureStep1",
	step2 = "Feature.Moments.Description.HowToCaptureStep2",
	step3 = "Feature.Moments.Description.HowToCaptureStep3",
	back = "Feature.Moments.Action.Back",
	done = "Feature.Moments.Action.Done",
	next = "Feature.Moments.Action.Continue",
}

local list = {
	{ image = Constants.HowToCaptureModalSteps.image1, descriptionKey = "step1" },
	{ image = Constants.HowToCaptureModalSteps.image2, descriptionKey = "step2" },
	{ image = Constants.HowToCaptureModalSteps.image3, descriptionKey = "step3" },
}

local function HowToCaptureModal(props)
	local localization = useLocalization(options)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local formFactor = useFormFactor()

	local state, setState = React.useState(1)

	local ref = React.useRef({ true })

	React.useEffect(function()
		if not ref.current[state] then
			ref.current[state] = true
			fireAnalyticsEvent(EventNames.FTUXHowToCaptureCarouselImpression)
		end
	end, { state })

	local onActivated = React.useCallback(function()
		setState(function(x)
			return math.max(1, x - 1)
		end)
	end, {})

	local callback = React.useCallback(function()
		setState(function(x)
			return math.min(#list, x + 1)
		end)
	end, {})

	local item = list[state]

	local children = {}
	for i = 1, #list do
		children["dot_" .. i] = React.createElement(View, {
			LayoutOrder = i,
			Size = UDim2.fromOffset(8, 8),
			tag = {
				["radius-circle bg-system-contrast"] = i == state,
				["radius-circle bg-system-emphasis"] = i ~= state,
			},
		})
	end

	return React.createElement(View, {
		tag = "position-center-center anchor-center-center size-full-full radius-large bg-surface-0",
		sizeConstraint = {
			MaxSize = if formFactor == FormFactor.Wide then Vector2.new(600, 700) else nil,
		},
	}, {
		CloseButtonContainer = React.createElement(View, {
			padding = {
				top = UDim.new(0, deviceInsets.top + tokens.Padding.Medium),
				right = UDim.new(0, deviceInsets.right + tokens.Padding.Medium),
			},
			tag = "position-top-right anchor-top-right auto-xy",
		}, {
			CloseButton = React.createElement(View, {
				onActivated = props.onClose,
				tag = "size-1100-1100 padding-medium radius-circle bg-over-media-0",
			}, {
				CloseIcon = React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					name = "icons/navigation/close_small",
					size = Foundation.Enums.IconSize.Small,
					style = tokens.Color.ActionEmphasis.Foreground,
					ZIndex = 2,
				}),
			}),
		}),

		Body = React.createElement(View, {
			padding = {
				top = UDim.new(0, deviceInsets.top + tokens.Padding.XLarge),
				bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Medium)),
				left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.Large)),
				right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.Large)),
			},
			tag = "col align-x-center align-y-center gap-large size-full",
		}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = localization.title,
				tag = "size-full-0 auto-y text-heading-large text-wrap text-align-x-center content-emphasis",
			}),

			StepImage = React.createElement(Image, {
				Image = item.image,
				LayoutOrder = 2,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.8, 0.45),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
			}),

			Dots = React.createElement(
				View,
				{ LayoutOrder = 3, tag = "row align-x-center align-y-center gap-small auto-xy" },
				children
			),

			Description = React.createElement(Text, {
				LayoutOrder = 4,
				Text = localization[item.descriptionKey],
				tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-muted",
			}),

			Nav = React.createElement(
				View,
				{ LayoutOrder = 5, tag = "row align-x-center align-y-center gap-medium size-full-0 auto-y" },
				{
					BackButton = if state > 1
						then React.createElement(Button, {
							fillBehavior = Foundation.Enums.FillBehavior.Fill,
							LayoutOrder = 1,
							onActivated = onActivated,
							size = Foundation.Enums.InputSize.Large,
							text = localization.back,
							variant = Foundation.Enums.ButtonVariant.Standard,
							width = UDim.new(1, 0),
						})
						else nil,

					NextButton = React.createElement(Button, {
						fillBehavior = Foundation.Enums.FillBehavior.Fill,
						LayoutOrder = 2,
						onActivated = if state < #list then callback else props.onClose,
						size = Foundation.Enums.InputSize.Large,
						text = if state < #list then localization.next else localization.done,
						variant = Foundation.Enums.ButtonVariant.Emphasis,
						width = UDim.new(1, 0),
					}),
				}
			),
		}),
	})
end

return HowToCaptureModal