local VoiceChatServiceManager = require(script.Parent.VoiceChatServiceManager)

local function getPlayerPrimaryPart(player) -- 4 equivalent calls inferred from this helper
	return player and player.Character and player.Character.PrimaryPart
end

local function getPlayerDistanceFrom(player, vector3: Vector3) -- 3 equivalent calls inferred from this helper
	local playerPrimaryPart = getPlayerPrimaryPart(player) -- inferred equivalent call
	local distance

	if playerPrimaryPart then
		distance = (playerPrimaryPart.Position - vector3).Magnitude
	end

	return distance
end

local function getComparator(vector3: Vector3) -- 1 equivalent call inferred from this helper
	return function(player, player2): boolean
		local playerPrimaryPart = getPlayerPrimaryPart(player) -- inferred equivalent call
		local playerPrimaryPart2 = getPlayerPrimaryPart(player2) -- inferred equivalent call
		if not playerPrimaryPart and not playerPrimaryPart2 then
			return player.Name:lower() < player2.Name:lower()
		elseif playerPrimaryPart and not playerPrimaryPart2 then
			return true
		elseif not playerPrimaryPart and playerPrimaryPart2 then
			return false
		end

		local playerDistanceFrom = getPlayerDistanceFrom(player, vector3) -- inferred equivalent call
		local playerDistanceFrom2 = getPlayerDistanceFrom(player2, vector3) -- inferred equivalent call

		return playerDistanceFrom < playerDistanceFrom2
	end
end

local function getSortedPlayers(object, object2, vector3: Vector3, p: number?, flag: boolean?, player, flag2: boolean?)
	local players = {}
	local comparator = getComparator(vector3) -- inferred equivalent call
	for userId, _ in pairs(object2.participants) do
		local player2 = object:GetPlayerByUserId(userId)

		if
			player2
			and player ~= player2
			and (flag2 or getPlayerPrimaryPart(player2)) -- inferred equivalent call
			and not (p and player2 and getPlayerDistanceFrom(player2, vector3) > p) -- inferred equivalent call
			and (not flag or object2:getRecentUsersInteractionData()[tostring(player2.UserId)])
		then
			table.insert(players, player2)
		end
	end

	table.sort(players, comparator)

	return players
end

return {
	getComparator = getComparator,
	getSortedPlayers = getSortedPlayers,
}