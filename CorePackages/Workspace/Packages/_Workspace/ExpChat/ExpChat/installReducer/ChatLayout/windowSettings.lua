local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Config = require(ExpChat.Config)

local Actions = ExpChat.Actions
local ConfigurationObjectsLoaded = require(Actions.ConfigurationObjectsLoaded)
local ChatWindowSettingsChanged = require(Actions.ChatWindowSettingsChanged)

local v = {
	Font = Config.ChatWindowFont,
	TextColor3 = Config.ChatWindowTextColor3,
	TextSize = Config.ChatWindowTextSize,
	TextStrokeColor3 = Config.ChatWindowTextStrokeColor,
	TextStrokeTransparency = Config.ChatWindowTextStrokeTransparency,
	BackgroundColor3 = Config.ChatWindowBackgroundColor3,
	BackgroundTransparency = Config.ChatWindowBackgroundTransparency,
	HeightScale = 1,
	WidthScale = 1,
	SpatialPanelTextSize = Config.ChatWindowSpatialPanelTextSize,
}

return Rodux.createReducer(v, {
	[ConfigurationObjectsLoaded.name] = function(p, p2)
		return Dictionary.join(p, p2.chatWindowSettings)
	end,

	[ChatWindowSettingsChanged.name] = function(byProperty, p)
		if not byProperty[p.property] then
			return byProperty
		end

		return Dictionary.join(byProperty, { [p.property] = p.value })
	end,
})