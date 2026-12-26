local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)
local CollectionViews = require(parent.CollectionViews)
local checkAndFormatPossibleLink = CollectionViews.checkAndFormatPossibleLink
local SduiText = require(script.Parent.SduiText)

local useTokens = Foundation.Hooks.useTokens

local FFlagSduiLinkTextStyleOverride = require(SduiSharedContent.Flags.FFlagSduiLinkTextStyleOverride)

local function SduiLinkText(props)
	local tokens = useTokens()
	local text = props.text
	local richText = props.richText

	if text then
		local color3
		if props.linkStyle and props.linkStyle.Color3 then
			color3 = props.linkStyle.Color3
		else
			color3 = tokens.Color.Content.Link.Color3
		end

		local text2 = string.format(
			"rgb(%d, %d, %d)",
			math.round(color3.R * 255),
			math.round(color3.G * 255),
			math.round(color3.B * 255)
		)

		local flag = not FFlagSduiLinkTextStyleOverride or props.isLinkBold ~= false
		local isLinkUnderlined = if FFlagSduiLinkTextStyleOverride then props.isLinkUnderlined == true else false

		local text3 = `<font color="{text2}">`
		local v = "</font>"

		if isLinkUnderlined then
			text3 ..= "<u>"
			v = "</u>" .. v
		end

		if flag then
			text3 ..= "<b>"
			v = "</b>" .. v
		end

		local success, result = checkAndFormatPossibleLink(text, nil, nil, text3, v)
		if success then
			text = result
			richText = true
		end
	end

	return React.createElement(
		SduiText,
		Cryo.Dictionary.join(props, {
			text = text,
			richText = richText,
			linkStyle = Cryo.None,
			isLinkBold = if FFlagSduiLinkTextStyleOverride then Cryo.None else nil,
			isLinkUnderlined = if FFlagSduiLinkTextStyleOverride then Cryo.None else nil,
		})
	)
end

return SduiLinkText