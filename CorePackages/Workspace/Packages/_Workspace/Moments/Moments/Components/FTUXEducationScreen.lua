local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local FormFactor = MomentsCommon.Enums.FormFactor

local HowToCaptureModal = require(Moments.Components.HowToCaptureModal)
local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local options = {
	title = "Feature.Moments.Label.CaptureLibrary",
	description = "Feature.Moments.Description.EmptyCapturesLibrary",
	howToCapture = "Feature.Moments.Action.HowToCapture",
}

FoundationCloudAssets.preloadAsset("pictograms/captures")

local function FTUXEducationScreen(props)
	local localization = useLocalization(options)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local formFactor = useFormFactor()

	local state, setState = React.useState(false)

	React.useEffect(function()
		fireAnalyticsEvent(EventNames.FTUXEducationScreenImpression)
	end, {})

	local onActivated = React.useCallback(function()
		fireAnalyticsEvent(EventNames.FTUXHowToCaptureButtonPressed)
		setState(true)
	end, {})

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	return React.createElement(View, {
		backgroundStyle = tokens.Color.Common.Scrim,
		tag = "position-center-center anchor-center-center size-full-full",
	}, {
		EducationCard = if not state
			then React.createElement(View, {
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
					CloseButton = React.createElement(IconButton, {
						icon = BuilderIcons.Icon.X,
						isCircular = true,
						onActivated = props.onClose,
						size = Foundation.Enums.InputSize.Large,
						testId = "--moments-ftux-education-close",
						variant = Foundation.Enums.ButtonVariant.Utility,
					}),
				}),

				Body = React.createElement(
					View,
					{
						padding = {
							top = UDim.new(0, deviceInsets.top + tokens.Padding.XLarge),
							bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Medium)),
							left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.Large)),
							right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.Large)),
						},
						tag = formFactor == FormFactor.Wide and "col align-x-center align-y-center gap-large size-full"
							or "col align-x-center align-y-center gap-medium size-full",
					},
					{
						Graphic = React.createElement(Image, {
							Image = FoundationCloudAssets.Assets["pictograms/captures"].assetId,

							imageStyle = tokens.Color.Content.Emphasis,
							LayoutOrder = 1,
							ScaleType = Enum.ScaleType.Fit,
							Size = if formFactor == FormFactor.Wide
								then UDim2.fromScale(0.7, 0.39375)
								else UDim2.fromScale(0.6, 0.33749999999999997),
							SizeConstraint = Enum.SizeConstraint.RelativeXX,
						}),

						Title = React.createElement(Text, {
							LayoutOrder = 2,
							Text = localization.title,
							tag = "auto-xy text-heading-large text-align-x-center content-emphasis",
						}),

						Description = React.createElement(Text, {
							LayoutOrder = 3,
							Text = localization.description,
							tag = "auto-xy text-body-large text-align-x-center content-muted",
						}),

						ButtonArea = React.createElement(
							View,
							{ LayoutOrder = 4, tag = "col align-x-center gap-medium size-full-0 auto-y" },
							{
								HowToCaptureButton = React.createElement(Button, {
									LayoutOrder = 1,
									onActivated = onActivated,
									size = Foundation.Enums.InputSize.Large,
									text = localization.howToCapture,
									variant = Foundation.Enums.ButtonVariant.Emphasis,
								}),
							}
						),
					}
				),
			})
			else nil,

		HowToCard = if state then React.createElement(HowToCaptureModal, { onClose = onClose }) else nil,
	})
end

return FTUXEducationScreen