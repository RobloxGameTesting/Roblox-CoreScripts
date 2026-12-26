local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local ControlState = require(Foundation.Enums.ControlState)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function buildDayTags(flag: boolean, bandRadiusTag: string?) -- 1 equivalent call inferred from this helper
	local bandRadiusTagSet = {
		["size-full text-title-small text-align-x-center text-align-y-center"] = true,
		["radius-circle"] = not flag,
	}
	if flag and bandRadiusTag and bandRadiusTag ~= "" then
		bandRadiusTagSet[bandRadiusTag] = true
	end
	return bandRadiusTagSet
end

local function CalendarGridDayLabel(props)
	local tokens = useTokens()
	local color3
	if props.isSelected then
		color3 = tokens.Inverse.Content.Emphasis.Color3
	elseif not props.isSelectable or not props.emphasizeText then
		color3 = tokens.Color.Content.Muted.Color3
	else
		color3 = tokens.Color.Content.Emphasis.Color3
	end
	local DISABLED_TRANSPARENCY
	if not (props.isSelected or props.isSelectable and props.emphasizeText) then
		DISABLED_TRANSPARENCY = Constants.DISABLED_TRANSPARENCY
	else
		DISABLED_TRANSPARENCY = 0
	end

	local dayTags = buildDayTags(props.highlight == true and not props.isSelected, props.bandRadiusTag) -- inferred equivalent call

	local result = React.useMemo(function()
		if props.onHoverEnter == nil then
			return nil
		end
		return function(p)
			if p == ControlState.Hover then
				props.onHoverEnter()
			end
		end
	end, { props.onHoverEnter })

	local day = React.createElement(Text, {
		backgroundStyle = if props.isSelected
			then tokens.Color.System.Contrast
			elseif props.highlight then tokens.Color.ActionStandard.Background
			else nil,

		onActivated = if props.isSelectable then props.onActivated else nil,
		onStateChanged = if props.isSelectable then result else nil,
		RichText = not props.isSelectable,
		stateLayer = {
			mode = if props.isSelected then StateLayerMode.Inverse else StateLayerMode.Default,
		},
		tag = dayTags,
		testId = props.testId,
		Text = if props.isSelectable then props.label else `<s>{props.label}</s>`,
		textStyle = {
			Color3 = color3,
			Transparency = DISABLED_TRANSPARENCY,
		},
	})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full",
	}, {
		Band = if props.bandPosition and props.bandSize
			then React.createElement(View, {
				backgroundStyle = tokens.Color.ActionStandard.Background,
				Position = props.bandPosition,
				Size = props.bandSize,
				tag = if props.bandRadiusTag and props.bandRadiusTag ~= "" then props.bandRadiusTag else nil,
				ZIndex = 0,
			})
			else nil,

		Day = day,
	})
end

return CalendarGridDayLabel