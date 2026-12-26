local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local FormFactor = MomentsCommon.Enums.FormFactor

local v = {
	title = "Feature.Moments.Label.NonInfiniteScrollEndTitle",
	description = "Feature.Moments.Description.NonInfiniteScrollEndBody",
	loadMore = "Feature.Moments.Action.Continue",
}

local v2 = {
	title = "Feature.Moments.Label.FeedEndTitle",
	description = "Feature.Moments.Label.FeedEndBody",
}

local function resolveLocalized(kind: string?, p: string): string? -- 3 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else p
end

local function MomentsEndStateView(props)
	local tokens = useTokens()
	local formFactor = useFormFactor()
	local isWide = formFactor == FormFactor.Wide
	local showLoadMore = props.showLoadMore ~= false

	local localization = useLocalization(if not showLoadMore then v2 else v)

	local localized = resolveLocalized(localization.title, "There are more Moments to watch") -- inferred equivalent call
	local localized2 = resolveLocalized( -- inferred equivalent call
		localization.description,
		"We've paused your feed. You can decide if you'd like to continue watching."
	)
	local localized3 = resolveLocalized(localization.loadMore, "Continue") -- inferred equivalent call

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center align-y-center gap-xxlarge size-full clip bg-surface-0",
	}, {
		Content = React.createElement(View, {
			tag = "col align-x-center gap-xxlarge size-full-0 auto-y",
			sizeConstraint = {
				MaxSize = if isWide then Vector2.new(420, math.huge) else nil,
			},
		}, {
			TextBlock = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col align-x-center gap-medium size-full-0 auto-y" },
				{
					Graphic = React.createElement(View, {
						LayoutOrder = 1,
						tag = "align-x-center align-y-center size-full-0 auto-y",
						Size = UDim2.new(1, 0, 0, 180),
					}, {
						IconCluster = React.createElement(View, {
							tag = "position-center-center anchor-center-center",
							Size = UDim2.fromOffset(94, 94),
							testId = "moments-end-state-icon-cluster",
						}, {
							TiltFrame = React.createElement(View, {
								tag = "position-center-center anchor-center-center stroke-standard stroke-default radius-large",
								Size = UDim2.fromOffset(115, 115),
								Rotation = -15,
								testId = "moments-end-state-tilt-frame",
								ZIndex = 1,
							}),
							Glyph = React.createElement(Icon, {
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								name = "icons/brands/moments_large",
								size = IconSize.Large,
								style = tokens.Color.Content.Emphasis,
								testId = "moments-end-state-brand-icon",
								ZIndex = 2,
							}),
						}),
					}),

					Title = React.createElement(Text, {
						LayoutOrder = 2,
						Text = localized,
						tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
					}),

					Description = React.createElement(Text, {
						LayoutOrder = 3,
						Text = localized2,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
					}),
				}
			),

			ButtonGroup = if showLoadMore
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = "col align-x-center gap-small auto-y",
					Size = UDim2.fromOffset(200, 0),
				}, {
					LoadMore = React.createElement(Button, {
						LayoutOrder = 1,
						fillBehavior = FillBehavior.Fill,
						onActivated = props.onLoadMore,
						size = InputSize.Medium,
						text = localized3,
						testId = "moments-end-state-load-more",
						variant = ButtonVariant.Standard,
						width = UDim.new(1, 0),
					}),
				})
				else nil,
		}),
	})
end

return MomentsEndStateView