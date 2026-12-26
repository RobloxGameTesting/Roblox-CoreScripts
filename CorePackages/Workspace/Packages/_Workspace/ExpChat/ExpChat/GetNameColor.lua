local Players = game:GetService("Players")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local fn

if GetFFlagTextChatEnableUniverseChatTabs() then
	fn = require(parent.ChatUIPrimitives).Utils.computeNameColor
else
	local colors = {
		Color3.new(253 / 255, 41 / 255, 67 / 255),
		Color3.new(1 / 255, 162 / 255, 1),
		Color3.new(2 / 255, 184 / 255, 87 / 255),
		BrickColor.new("Alder").Color,
		BrickColor.new("Bright orange").Color,
		BrickColor.new("Bright yellow").Color,
		BrickColor.new("Light reddish violet").Color,
		BrickColor.new("Brick yellow").Color,
	}

	local function GetNameValue(text: string)
		local nameValue = 0
		for i = 1, #text do
			local byte = string.byte(string.sub(text, i, i))
			local v = #text - i + 1
			if #text % 2 == 1 then
				v -= 1
			end
			if v % 4 >= 2 then
				byte = -byte
			end
			nameValue += byte
		end
		return nameValue
	end

	fn = function(text: string)
		return colors[(GetNameValue(text) + 0) % #colors + 1]
	end
end

local function GetNameColor(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		if player.Team ~= nil then
			return player.TeamColor.Color
		end

		return fn(player.Name)
	end

	return Color3.fromRGB(255, 255, 255)
end

return GetNameColor