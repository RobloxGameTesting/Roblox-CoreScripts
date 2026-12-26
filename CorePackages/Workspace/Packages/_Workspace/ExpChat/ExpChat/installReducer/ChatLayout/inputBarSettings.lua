local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Config = require(ExpChat.Config)
local None = require(parent.llama).None

local Actions = ExpChat.Actions
local ConfigurationObjectsLoaded = require(Actions.ConfigurationObjectsLoaded)
local ChatInputBarSettingsChanged = require(Actions.ChatInputBarSettingsChanged)

local v = {
	BackgroundTransparency = Config.ChatInputBarBackgroundTransparency,
	BackgroundColor3 = Config.ChatInputBarBackgroundColor,
	TextSize = Config.ChatInputBarTextSize,
	TextColor3 = Config.ChatInputBarTextColor3,
	SpatialPanelTextSize = Config.ChatInputBarSpatialPanelTextSize,
	TextStrokeColor3 = Config.ChatInputBarTextStrokeColor,
	TextStrokeTransparency = Config.ChatInputBarTextStrokeTransparency,
	FontFace = Config.ChatInputBarFontFace,
	PlaceholderColor3 = Config.ChatInputBarPlaceholderColor,
	KeyboardKeyCode = Config.ChatInputBarDefaultFocusKeyCode,
	AutocompleteEnabled = Config.ChatInputBarDefaultAutocompleteEnabled,
}

return Rodux.createReducer(v, {
	[ConfigurationObjectsLoaded.name] = function(p, p2)
		return Dictionary.join(p, p2.chatInputBarSettings)
	end,

	[ChatInputBarSettingsChanged.name] = function(byProperty, p)
		local _ = p.value

		if byProperty[p.property] == nil and p.property ~= "TextBox" then
			return byProperty
		end
		local v = if p.property == "TextBox" and p.value == nil then None else p.value

		return Dictionary.join(byProperty, { [p.property] = v })
	end,
})