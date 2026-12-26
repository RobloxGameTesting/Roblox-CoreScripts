local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local EventDetailsActionBarSkeleton = require(script.Parent.EventDetailsActionBarSkeleton)

local FFlagLuaAppSduiEventDetailsActionBarInFeed = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsActionBarInFeed

local function EventDetailsFeedSkeleton()
	local tokens = useTokens()

	local size_1400 = tokens.Size.Size_1400
	local yOffset = tokens.Typography.CaptionLarge.LineHeight * tokens.Typography.CaptionLarge.FontSize
	local yOffset2 = tokens.Typography.HeadingSmall.LineHeight * tokens.Typography.HeadingSmall.FontSize
	local yOffset3 = tokens.Typography.CaptionMedium.LineHeight * tokens.Typography.CaptionMedium.FontSize * 3

	return React.createElement(
		View,
		{ tag = "col gap-large size-full auto-y padding-top-medium", testId = "--event-details-feed-skeleton" },
		{
			AttributionRow = React.createElement(
				View,
				{ tag = "row align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 1 },
				{
					Icon = React.createElement(Skeleton, {
						Size = UDim2.fromOffset(size_1400, size_1400),
						radius = Radius.Medium,
						LayoutOrder = 1,
					}),
					TextColumn = React.createElement(
						View,
						{ tag = "col fill gap-small auto-xy", LayoutOrder = 2 },
						{
							Title = React.createElement(Skeleton, {
								Size = UDim2.fromOffset(tokens.Size.Size_2800 * 2, yOffset),
								radius = Radius.Small,
								LayoutOrder = 1,
							}),
							Host = React.createElement(Skeleton, {
								Size = UDim2.fromOffset(tokens.Size.Size_2800, yOffset),
								radius = Radius.Small,
								LayoutOrder = 2,
							}),
						}
					),
				}
			),

			ActionBar = if FFlagLuaAppSduiEventDetailsActionBarInFeed
				then React.createElement(
					View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
					{
						Skeleton = React.createElement(EventDetailsActionBarSkeleton),
					}
				)
				else nil,

			Description = React.createElement(
				View,
				{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 3 },
				{
					Header = React.createElement(Skeleton, {
						Size = UDim2.fromOffset(tokens.Size.Size_2800 * 2, yOffset2),
						radius = Radius.Small,
						LayoutOrder = 1,
					}),
					Text = React.createElement(Skeleton, {
						Size = UDim2.new(1, 0, 0, yOffset3),
						radius = Radius.Small,
						LayoutOrder = 2,
					}),
				}
			),
		}
	)
end

return React.memo(EventDetailsFeedSkeleton)