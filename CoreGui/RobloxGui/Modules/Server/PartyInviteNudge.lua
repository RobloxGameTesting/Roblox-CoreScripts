local osPlatformSet = {
	Windows = true,
	iOS = true,
	Android = true,
	OSX = true,
	Win32 = true,
	Windows_Universal = true,
}

local function isOnPartySupportedDevice(p): boolean -- 2 equivalent calls inferred from this helper
	return p.VRDevice == "" and typeof(p.OsPlatform) == "string" and osPlatformSet[p.OsPlatform] == true
end

local function tryCreate(player, player2, callback)
	if not player then
		return false
	end

	if player.PartyId == "" or player2.PartyId ~= "" then
		return false
	elseif not isOnPartySupportedDevice(player) or not isOnPartySupportedDevice(player2) then -- inferred equivalent call
		return false
	end

	local success, result = callback(player.UserId, player2.UserId, "PartyInviteNudgeInExperience")
	return success and typeof(result) == "table" and result.nudge ~= nil
end

return {
	isOnPartySupportedDevice = isOnPartySupportedDevice,
	tryCreate = tryCreate,
}