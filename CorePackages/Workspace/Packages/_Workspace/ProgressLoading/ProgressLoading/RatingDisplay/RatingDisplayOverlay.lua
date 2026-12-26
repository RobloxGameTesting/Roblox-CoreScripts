local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local InExperienceLocales = require(parent.InExperienceLocales)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local RatingBadgeView = require(script.Parent.RatingBadgeView)
local RatingDisplayTypes = require(script.Parent.RatingDisplayTypes)
local useRatingBadgeViewModel = require(script.Parent.useRatingBadgeViewModel)

local LocalizationService = game:GetService("LocalizationService")

local function OverlayBadge(props)
	local ratingBadgeViewModel = useRatingBadgeViewModel(props.controller)

	local signalState = SignalsReact.useSignalState(props.getVariant)
	local compact = SignalsReact.useSignalState(props.getCompact)
	local anchorbottomcenter = SignalsReact.useSignalState(props.getCarried)
	local fade = SignalsReact.useSignalBinding(props.getFade)
	local variant = anchorbottomcenter and "Card" or signalState
	return React.createElement(
		Foundation.View,
		{ tag = "size-full-full padding-bottom-large" },
		{
			Holder = React.createElement(Foundation.View, {
				tag = {
					["auto-xy"] = true,
					["anchor-bottom-center"] = anchorbottomcenter,
					["anchor-center-center"] = not anchorbottomcenter,
				},
				Position = if anchorbottomcenter then UDim2.fromScale(0.5, 1) else nil,
				Visible = false,
				ref = props.holderRef,
				testId = "rating-display-overlay",
			}, {
				Badge = if ratingBadgeViewModel.content
					then React.createElement(RatingBadgeView, {
						variant = variant,
						compact = compact,
						content = ratingBadgeViewModel.content,
						fade = fade,
						onPresented = ratingBadgeViewModel.onPresented,
					})
					else nil,
			}),
		}
	)
end

local function RatingDisplayOverlay(props)
	local localization = React.useMemo(function()
		return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end, {})

	return React.createElement(Foundation.FoundationProvider, {
		colorMode = Foundation.Enums.ColorMode.Dark,
	}, {
		Localization = React.createElement(Localization.LocalizationProvider, {
			localization = localization,
		}, {
			Badge = React.createElement(OverlayBadge, props),
		}),
	})
end

return RatingDisplayOverlay