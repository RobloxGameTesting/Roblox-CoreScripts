local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local ItemCardPriceLine = AvatarExperienceUIKit.ItemCardComponents.ItemCardPriceLine

local PinSeparation = require(script.Parent.Parent.AvatarSpin.PinSeparation)
local CalloutItemInfo = require(script.Parent.Parent.AvatarSpin.CalloutItemInfo)

local udim = UDim2.fromOffset(-1000, -1000)

local function renderLeader(props)
	local callout = props.callout
	local lastValue, lastValue2, v

	local mapped = React.joinBindings({ props.pinStates, props.reveal }):map(function(list)
		local entry = list[1][callout.id]
		local v2 = list[2][callout.id] or 0
		if entry == lastValue and v2 == lastValue2 then
			return v
		end
		lastValue = entry
		lastValue2 = v2
		if not entry or entry.opacity <= 0 then
			v = nil
			return nil
		end
		local product = (callout.attachPoint - entry.position) * v2
		v = {
			midpoint = entry.position + product / 2,
			length = product.Magnitude,
			rotation = math.deg(math.atan2(product.Y, product.X)),
			transparency = 1 - 0.8 * v2 * entry.opacity,
		}
		return v
	end)
	return React.createElement(View, {
		tag = "anchor-center-center",
		testId = `InspectAvatarCalloutLeader_{callout.id}`,
		backgroundStyle = mapped:map(function(value)
			return { Color3 = props.leaderColor, Transparency = if value then value.transparency else 1 }
		end),
		Position = mapped:map(function(value)
			return if value then UDim2.fromOffset(value.midpoint.X, value.midpoint.Y) else udim
		end),
		Size = mapped:map(function(value)
			return UDim2.fromOffset(if value then value.length else 0, 1)
		end),
		Rotation = mapped:map(function(value)
			return if value then value.rotation else 0
		end),
	})
end

local function renderCardContent(props)
	return React.createElement(View, {
		tag = {
			["col gap-xxsmall padding-small radius-medium bg-over-media-0"] = true,
			["stroke-thick stroke-action-emphasis"] = props.isFocused,
			["stroke-standard stroke-muted"] = not props.isFocused,
		},
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		onActivated = props.onActivated,
		testId = `InspectAvatarCallout_{props.id}`,
	}, {
		Name = React.createElement(Text, {
			tag = "size-full-0 auto-y text-label-small text-align-x-left text-truncate-end content-emphasis",
			Text = props.name,
			LayoutOrder = 1,
		}),
		Footer = React.createElement(
			View,
			{ tag = "row align-x-right align-y-center size-full-0 auto-y", LayoutOrder = 2 },
			{
				Price = if props.priceLineContent
					then React.createElement(
						View,
						{ tag = "fill auto-y", LayoutOrder = 1 },
						{
							PriceLine = React.createElement(ItemCardPriceLine, {
								content = props.priceLineContent,
							}),
						}
					)
					else nil,

				Buy = if props.buyText
					then React.createElement(Button, {
						testId = `InspectAvatarCalloutBuy_{props.id}`,
						text = props.buyText,
						size = InputSize.XSmall,
						variant = ButtonVariant.Emphasis,
						onActivated = props.onBuy,
						LayoutOrder = 2,
					})
					else nil,
			}
		),
	})
end

local function renderCard(props)
	local callout = props.callout
	local position = callout.position + callout.size / 2

	local mapped = if props.settledReveal == nil
		then props.reveal:map(function(value)
			return value[callout.id] or 0
		end)
		else nil

	return React.createElement(
		View,
		{
			tag = "anchor-center-center",
			Position = UDim2.fromOffset(position.X, position.Y),
			Size = UDim2.fromOffset(callout.size.X + 6, callout.size.Y + 6),
			GroupTransparency = if mapped
				then mapped:map(function(value: number)
					return 1 - value
				end)
				else nil,

			scale = if mapped
				then mapped:map(function(value: number)
					return value * 0.09999999999999998 + 0.9
				end)
				else nil,

			Visible = if mapped
				then mapped:map(function(value: number)
					return value > 0.01
				end)
				else nil,
		},
		{ Card = renderCardContent(callout) }
	)
end

local function AnimatedCallout(props)
	if props.settledReveal == 0 then
		return nil
	end
	if props.layer == "leader" then
		return renderLeader(props)
	end
	return renderCard(props)
end

return AnimatedCallout