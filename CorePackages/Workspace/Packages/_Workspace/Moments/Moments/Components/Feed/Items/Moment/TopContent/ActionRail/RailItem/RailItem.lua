local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local Foundation = require(parent.Foundation)

local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local FFlagMomentsActionRailSpacing = require(Moments.Flags.FFlagMomentsActionRailSpacing)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function formatCount(p: number?, countIsCapped: boolean): string
	if p == nil then
		return ""
	end

	local text
	if p >= 1_000_000 then
		text = string.format("%.1fM", p / 1_000_000)
	elseif p >= 1000 then
		text = string.format("%.1fK", p / 1000)
	else
		text = tostring(p)
	end

	return if countIsCapped then `{text}+` else text
end

local function RailItem(props)
	local count = props.count

	local nextOrder = ReactUtils.createNextOrder()
	local tokens = useTokens()

	local mapped = props.animationRatio:map(function(value: number)
		return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, value)
	end)

	local tag = FFlagMomentsActionRailSpacing
		and "col align-x-center align-y-center gap-small size-1200-1200 auto-xy radius-medium"
		or "col align-x-center align-y-center gap-xsmall size-1200-1200 radius-medium"
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = tag,
		isDisabled = props.isDisabled,
		onActivated = props.onActivated,
		ref = props.nativeRef,
		testId = props.testId,
	}, {
		Slot = if type(props.slot) == "string"
			then React.createElement(Icon, {
				LayoutOrder = nextOrder(),
				name = props.slot,
				size = IconSize.Large,
				style = mapped,
			})
			else React.createElement(View, {
				tag = "auto-xy",
				Active = props.isDisabled ~= false,
				LayoutOrder = nextOrder(),
			}, props.slot),

		Count = if count
			then React.createElement(Text, {
				LayoutOrder = nextOrder(),
				tag = "auto-xy text-caption-large text-align-x-center content-emphasis",
				Text = count:map(function(value: number?)
					return formatCount(value, props.countIsCapped == true)
				end),
				Visible = count:map(function(value: number?)
					return value ~= nil
				end),
				textStyle = mapped,
			})
			else nil,
	})
end

return React.memo(RailItem)