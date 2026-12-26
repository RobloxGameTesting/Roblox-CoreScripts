local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local defineFastInt = game:DefineFastInt("AXJourneySessionTimeoutMinutes", 30)

local function getLocalUserId()
	local localPlayer = Players.LocalPlayer
	return if localPlayer then localPlayer.UserId else 0
end

local function createJourneySession(data) -- 1 equivalent call inferred from this helper
	local guid = ""
	local lastUserId = 0
	local lastTime = 0

	local function get()
		local now = data.now()
		local userId = data.getUserId()
		if guid == "" or userId ~= lastUserId or now - lastTime > data.timeoutSeconds then
			guid = HttpService:GenerateGUID(false)
			lastUserId = userId
		end
		lastTime = now
		return guid
	end

	return { get = get }
end

local journeySession = createJourneySession({ -- inferred equivalent call
	now = os.time,
	getUserId = getLocalUserId,
	timeoutSeconds = defineFastInt * 60,
})
return {
	createJourneySession = createJourneySession,
	get = journeySession.get,
}