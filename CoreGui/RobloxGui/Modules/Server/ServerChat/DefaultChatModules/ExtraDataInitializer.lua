local config = {
	Groups = {
		{
			GroupId = 1200769,

			ChatColor = Color3.new(1, 215 / 255, 0),
		},
	},
	Players = { {} },
}

local function MakeIsInGroup(groupId, rank) -- 1 equivalent call inferred from this helper
	assert(type(rank) == "nil" or type(rank) == "number", "requiredRank must be a number or nil")

	return function(player)
		if player and player.UserId then
			local _userId = player.UserId

			local v = false
			local success, result = pcall(function()
				if rank then
					v = player:GetRankInGroup(groupId) > rank
				else
					v = player:IsInGroup(groupId)
				end
			end)
			if not success and result then
				print("Error checking in group: " .. result)
			end

			return v
		end

		return false
	end
end

local function ConstructIsInGroups()
	if config.Groups then
		for _, group in pairs(config.Groups) do
			group.IsInGroup = MakeIsInGroup(group.GroupId, group.Rank) -- inferred equivalent call
		end
	end
end
ConstructIsInGroups()

local Players = game:GetService("Players")

local function GetSpecialChatColor(childName)
	if config.Players then
		local player = Players:FindFirstChild(childName)
		if player then
			for _, player2 in pairs(config.Players) do
				if player.UserId == player2.UserId then
					return player2.ChatColor
				end
			end
		end
	end
	if config.Groups then
		for _, group in pairs(config.Groups) do
			if group.IsInGroup(Players:FindFirstChild(childName)) then
				return group.ChatColor
			end
		end
	end
end

local function Run(object)
	local colors = {
		Color3.new(253 / 255, 41 / 255, 67 / 255),
		Color3.new(1 / 255, 162 / 255, 1),
		Color3.new(2 / 255, 184 / 255, 87 / 255),
		BrickColor.new("Bright violet").Color,
		BrickColor.new("Bright orange").Color,
		BrickColor.new("Bright yellow").Color,
		BrickColor.new("Light reddish violet").Color,
		BrickColor.new("Brick yellow").Color,
	}

	local function GetNameValue(name)
		local nameValue = 0
		for i = 1, #name do
			local byte = string.byte(string.sub(name, i, i))
			local v = #name - i + 1
			if #name % 2 == 1 then
				v -= 1
			end
			if v % 4 >= 2 then
				byte = -byte
			end
			nameValue += byte
		end
		return nameValue
	end

	local function ComputeNameColor(name) -- 1 equivalent call inferred from this helper
		return colors[(GetNameValue(name) + 0) % #colors + 1]
	end

	local function GetNameColor(speaker) -- 2 equivalent calls inferred from this helper
		local player = speaker:GetPlayer()
		if player and player.Team ~= nil then
			return player.TeamColor.Color
		end

		return ComputeNameColor(speaker.Name) -- inferred equivalent call
	end

	local function onNewSpeaker(speaker)
		local speaker2 = object:GetSpeaker(speaker)
		if not speaker2:GetExtraData("NameColor") then
			speaker2:SetExtraData("NameColor", GetNameColor(speaker2)) -- inferred equivalent call
		end
		if not speaker2:GetExtraData("ChatColor") then
			local specialChatColor = GetSpecialChatColor(speaker)
			if specialChatColor then
				speaker2:SetExtraData("ChatColor", specialChatColor)
			end
		end
		if not speaker2:GetExtraData("Tags") then
			speaker2:SetExtraData("Tags", {})
		end
	end

	object.SpeakerAdded:connect(onNewSpeaker)

	for _, speaker in pairs(object:GetSpeakerList()) do
		onNewSpeaker(speaker)
	end

	local connections = {}
	Players.PlayerAdded:connect(function(player)
		local changedConnection = player.Changed:connect(function(kind)
			local speaker = object:GetSpeaker(player.Name)
			if speaker and (kind == "TeamColor" or kind == "Neutral" or kind == "Team") then
				speaker:SetExtraData("NameColor", GetNameColor(speaker)) -- inferred equivalent call
			end
		end)
		connections[player] = changedConnection
	end)

	Players.PlayerRemoving:connect(function(player)
		local connection = connections[player]
		if connection then
			connection:Disconnect()
		end
		connections[player] = nil
	end)
end

return Run