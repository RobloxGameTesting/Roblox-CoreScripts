local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Interactable = require(Foundation.Components.Interactable)

local GuiObjectChildren = require(Foundation.Utility.GuiObjectChildren)
local Types = require(Foundation.Components.Types)
local indexBindable = require(Foundation.Utility.indexBindable)
local normalizeFontFace = require(Foundation.Utility.normalizeFontFace)
local useDefaultTags = require(Foundation.Utility.useDefaultTags)
local withDefaults = require(Foundation.Utility.withDefaults)
local withGuiObjectProps = require(Foundation.Utility.withGuiObjectProps)

local useStyleTags = require(Foundation.Providers.Style.useStyleTags)

local FontScales = require(script.Parent.FontScales)

local options = {
	AutoLocalize = false,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	isDisabled = false,
}

local function Text(p, ref)
	local button = withDefaults(p, options)

	local hasOnStateChanged = button.onStateChanged ~= nil
		or button.onActivated ~= nil
		or button.onSecondaryActivated ~= nil

	local text = button.backgroundStyle ~= nil
		and "gui-object-defaults text-defaults text-size-defaults text-color-defaults x-default-transparency"
		or "gui-object-defaults text-defaults text-size-defaults text-color-defaults"
	if button.fontStyle and button.fontStyle.FontSize then
		text ..= " x-default-text-size"
	end

	local defaultTags = useDefaultTags(button.tag, text)
	local styleTags = useStyleTags(defaultTags)

	local fontFace = React.useMemo(function()
		local font = if button.fontStyle ~= nil then button.fontStyle.Font else nil
		return normalizeFontFace(font)
	end, { button.fontStyle })

	local y = React.useMemo(function()
		if
			button.fontStyle == nil
			or button.fontStyle.LineHeight == nil
			or button.fontStyle.FontSize == nil
			or fontFace == nil
		then
			return 0
		end

		local family
		if ReactIs.isBinding(fontFace) then
			family = fontFace:getValue().Family
		else
			family = fontFace.Family
		end

		local fontScale = FontScales[family]

		if fontScale == nil then
			return 0
		end

		local ratio = button.fontStyle.FontSize / fontScale
		local product = button.fontStyle.LineHeight * fontScale
		local difference = ratio * product - button.fontStyle.FontSize
		return difference / 2
	end, { fontFace, button.fontStyle })

	if button.padding == nil and y ~= 0 then
		button.padding = Vector2.new(0, y)
	end

	local component = hasOnStateChanged and "TextButton" or "TextLabel"
	local props = withGuiObjectProps(button, {
		AutoButtonColor = if component == "TextButton" then button.AutoButtonColor else nil,
		FontFace = fontFace,
		LineHeight = if button.fontStyle ~= nil then button.fontStyle.LineHeight else nil,
		OpenTypeFeatures = button.OpenTypeFeatures,
		RichText = button.RichText,
		Text = button.Text,
		TextColor3 = if button.textStyle then indexBindable(button.textStyle, "Color3") else nil,
		TextTransparency = if button.textStyle then indexBindable(button.textStyle, "Transparency") else nil,
		TextDirection = button.TextDirection,
		TextScaled = button.TextScaled,
		TextSize = if button.fontStyle ~= nil then button.fontStyle.FontSize else nil,
		TextTruncate = button.TextTruncate,
		TextWrapped = button.TextWrapped,
		TextXAlignment = button.TextXAlignment,
		TextYAlignment = button.TextYAlignment,

		ref = ref,
		[React.Tag] = styleTags,
	})
	local currentComponent = component

	if hasOnStateChanged then
		currentComponent = Interactable
		props.component = component
		props.onActivated = button.onActivated
		props.onSecondaryActivated = button.onSecondaryActivated
		props.onStateChanged = button.onStateChanged
		props.stateLayer = button.stateLayer
		props.isDisabled = button.isDisabled
		props.cursor = button.cursor
	end

	return React.createElement(currentComponent, props, GuiObjectChildren(button))
end

return React.memo(React.forwardRef(Text))