local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local UIBlox = require(parent.UIBlox)
local Colors = UIBlox.App.Style.Colors

local Config = require(ExpChat.Config)
local ChatWindowBackgroundColor3 = Config.ChatWindowBackgroundColor3

local ClientSettingsUtility = {}

function ClientSettingsUtility.getBackgroundColor(guiObject, p)
	if guiObject.BackgroundColor3 == ChatWindowBackgroundColor3 then
		return Colors.Flint:Lerp(guiObject.BackgroundColor3, p.preferredTransparency)
	end
	return guiObject.BackgroundColor3
end

function ClientSettingsUtility.getBackgroundTransparency(guiObject, p)
	return guiObject.BackgroundTransparency * p.preferredTransparency
end

return ClientSettingsUtility