local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local t = require(CorePackages.Packages.t)
local MessageBus = require(CorePackages.Workspace.Packages.MessageBus).MessageBus

local messageDescriptor = {
	mid = MessageBus.getMessageId("CoplaySession", "statusChanged"),
	validateParams = t.strictInterface({
		universeId = t.string,
		isCoplaySession = t.boolean,
	}),
}

local function createCoplaySessionReporter(data)
	local connections = {}
	local flag = false
	local friendStatusChanged = false

	local function stop() -- 1 equivalent call inferred from this helper
		flag = false
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	local function publish(isCoplaySession: boolean) -- 2 equivalent calls inferred from this helper
		data.publish({
			universeId = data.getUniverseId(),
			isCoplaySession = isCoplaySession,
		})
	end

	local function reportFriendStatus(player, friendStatus) -- 1 equivalent call inferred from this helper
		local localPlayer = data.players.LocalPlayer

		if
			flag
			and localPlayer
			and localPlayer.Parent == data.players
			and player ~= localPlayer
			and player.Parent == data.players
			and friendStatus == Enum.FriendStatus.Friend
		then
			friendStatusChanged = true
			stop() -- inferred equivalent call
			publish(true) -- inferred equivalent call
		end
	end

	local function lookUpFriendStatus(p, player)
		local success, friendStatus = pcall(p.GetFriendStatus, p, player)
		if success then
			reportFriendStatus(player, friendStatus) -- inferred equivalent call
		end
	end

	local function checkPlayer(player) -- 1 equivalent call inferred from this helper
		local localPlayer = data.players.LocalPlayer

		if
			flag
			and localPlayer
			and localPlayer.Parent == data.players
			and player ~= localPlayer
			and player.Parent == data.players
		then
			task.spawn(lookUpFriendStatus, localPlayer, player)
		end
	end

	local function start()
		local localPlayer = data.players.LocalPlayer
		if flag or friendStatusChanged or not localPlayer then
			return
		end
		flag = true
		publish(false) -- inferred equivalent call
		table.insert(connections, localPlayer.FriendStatusChanged:Connect(reportFriendStatus))
		table.insert(connections, data.players.PlayerAdded:Connect(checkPlayer))
		for _, player in data.players:GetPlayers() do
			checkPlayer(player) -- inferred equivalent call
		end
	end

	return {
		start = start,
		stop = stop,
	}
end

local coplaySessionReporter

local function getDefault()
	if coplaySessionReporter == nil then
		coplaySessionReporter = createCoplaySessionReporter({
			players = Players,
			getUniverseId = function(): string
				return tostring(game.GameId)
			end,
			publish = function(p)
				MessageBus.publish(messageDescriptor, p)
			end,
		})
	end
	return coplaySessionReporter
end

return {
	new = createCoplaySessionReporter,
	getDefault = getDefault,
	MessageDescriptor = messageDescriptor,
}