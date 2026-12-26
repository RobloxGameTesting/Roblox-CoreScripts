local Players = game:GetService("Players")
local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local commandErrorCodes = {
	ChattingToSelf = 1,
	NoMatches = 2,
	MultipleMatches = 3,
}

local function getUserNameFromChattedName(text, name, p)
	if name == text then
		return name, commandErrorCodes.ChattingToSelf
	end

	local players = Players:GetPlayers()

	for _, player in pairs(players) do
		if string.lower(player.Name) == string.lower(text) then
			return player.Name, nil
		end
	end

	local count = 0
	local playerName

	if ChatSettings.PlayerDisplayNamesEnabled then
		for _, player in pairs(players) do
			if player.Name ~= name and string.lower(player.DisplayName) == string.lower(text) then
				count += 1
				playerName = player.Name
			end
		end
	end

	if count == 1 then
		return playerName, nil
	elseif count == 0 then
		if p == text then
			return p, commandErrorCodes.ChattingToSelf
		end
		return text, commandErrorCodes.NoMatches
	end
	if count >= 2 then
		return text, commandErrorCodes.MultipleMatches
	end
end

local function getUsersWithDisplayNameString(text, name)
	local names = {}
	local users = ""

	local players = Players:GetPlayers()

	for _, player in pairs(players) do
		if player.Name ~= name and string.lower(player.DisplayName) == string.lower(text) then
			table.insert(names, player.Name)
		end
	end

	for k, name2 in pairs(names) do
		if k ~= #names then
			users ..= "@" .. name2 .. ", "
		else
			users ..= "@" .. name2
		end
	end

	return users
end

return {
	CommandErrorCodes = commandErrorCodes,
	getUserNameFromChattedName = getUserNameFromChattedName,
	getUsersWithDisplayNameString = getUsersWithDisplayNameString,
}