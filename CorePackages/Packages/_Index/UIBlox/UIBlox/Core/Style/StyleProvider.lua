local parent = script.Parent
local parent2 = parent.Parent.Parent
local style = parent2.App.Style
local Roact = require(parent2.Parent.Roact)
local t = require(parent2.Parent.t)
local validateStyle = require(style.Validator.validateStyle)
local StyleContext = require(parent.StyleContext)
local getTextSizeOffset = require(parent2.Utility.getTextSizeOffset)

local StyleTypes = require(style.StyleTypes)
local Themes = require(style.Themes)
local Constants = require(style.Constants)
local getFontFromName = require(style.Fonts.getFontFromName)
local Tokens = require(style.Tokens)

local getTokens = Tokens.getTokens
local getFoundationTokens = Tokens.getFoundationTokens
local Mappers = Tokens.Mappers

local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object
local GetEngineFeatureSafe = require(parent3.UIBlox.Core.Utility.GetEngineFeatureSafe)
local EnablePreferredTextSizeSetting = GetEngineFeatureSafe("EnablePreferredTextSizeSetting")

local StyleProvider = Roact.Component:extend("StyleProvider")

StyleProvider.validateProps = t.strictInterface({
	style = t.optional(validateStyle),
	derivedValues = t.optional(t.table),
	[Roact.Children] = t.table,
})

local v = {
	Theme = Themes.DarkTheme,
	Settings = {
		PreferredTransparency = 1,
		ReducedMotion = false,
		PreferredTextSize = if EnablePreferredTextSizeSetting then Enum.PreferredTextSize.Medium else nil,
		Scale = 1,
	},
}

local v2 = { textSizeOffset = 0 }

function StyleProvider:init()
	self:setState({
		style = self.props.style,
		derivedValues = self.props.derivedValues,
	})
end

function StyleProvider:updateTextSizeOffset(font)
	local textSizeOffset, textSizeOffset2 = getTextSizeOffset(font)
	if textSizeOffset then
		self:setState({
			derivedValues = { textSizeOffset = textSizeOffset2 },
		})
	end
end

function StyleProvider:didUpdate(_, p)
	if p.style and p.style.Settings.PreferredTextSize ~= self.state.style.Settings.PreferredTextSize then
		self:updateTextSizeOffset(self.state.style.Font.Body.Font)
	end
end

function StyleProvider:render()
	local style = Object.assign({}, v, self.state.style)
	local derivedValues = Object.assign({}, v2, self.state.derivedValues)

	if style.Tokens == nil then
		local v3
		if style.Theme == Themes.LightTheme then
			v3 = Constants.ThemeName.Light
		else
			v3 = Constants.ThemeName.Dark
		end
		local defaultDeviceType = Constants.DefaultDeviceType
		local scale = style.Settings.Scale

		local tokens = getTokens(defaultDeviceType, v3, scale)
		local foundationTokens = getFoundationTokens(defaultDeviceType, v3, scale)
		tokens = Mappers.mapColorTokensToFoundation(tokens, foundationTokens)
		style.Theme = Mappers.mapThemeToFoundation(style.Theme, foundationTokens)
		style.Tokens = Mappers.addFoundationFlatKeys(tokens, foundationTokens)
	end

	if style.Font == nil then
		style.Font = getFontFromName(Constants.FontName.Gotham, style.Tokens)
	end

	return Roact.createElement(
		StyleContext.Provider,
		{
			value = {
				style = style,
				update = function(_, style)
					if self.mounted then
						self:setState({ style = style })
					end
				end,
				derivedValues = derivedValues,
			},
		},
		Roact.oneChild(self.props[Roact.Children])
	)
end

function StyleProvider:didMount()
	self.mounted = true
end

function StyleProvider:willUnmount()
	self.mounted = false
end

return StyleProvider