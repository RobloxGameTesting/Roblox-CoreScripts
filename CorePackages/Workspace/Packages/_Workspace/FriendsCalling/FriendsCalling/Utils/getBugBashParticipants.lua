local FriendsCalling = script:FindFirstAncestor("FriendsCalling")

local createRecentCallsStore = require(FriendsCalling.Stores.GetRecentCallsStore.createRecentCallsStore)

local function getCallingParticipant(callingState, userId: number) -- 1 equivalent call inferred from this helper
	if callingState == nil or type(callingState.participants) ~= "table" then
		return nil
	end
	local participant = callingState.participants[tostring(userId)]
	return if type(participant) == "table" then participant else nil
end

local function getName(callingParticipant, userId: number)
	if callingParticipant then
		for _, key in { "combinedName", "displayName" } do
			local entry = callingParticipant[key]
			if type(entry) == "string" and entry ~= "" then
				return entry
			end
		end
	end
	return `User {userId}`
end

local function getUserIds(item)
	local userIds = {}
	local function add(userId: number?) -- 3 equivalent calls inferred from this helper
		if userId ~= nil and userId ~= 0 and not table.find(userIds, userId) then
			table.insert(userIds, userId)
		end
	end

	if item.call then
		add(item.call.initiatorUserId) -- inferred equivalent call
		for _, participant in item.call.participants do
			add(participant.userId) -- inferred equivalent call
		end
	end
	local callingState = item.callingState
	if callingState and type(callingState.participants) == "table" then
		for k in callingState.participants do
			add(tonumber(k)) -- inferred equivalent call
		end
	end
	return userIds
end

local function getBugBashParticipants(items, p: number?)
	local bugBashParticipants = {}
	local userIdSet = {}

	for _, item in items do
		local call = item.call
		local callingState = item.callingState
		for _, userId in getUserIds(item) do
			if userId == p or userIdSet[userId] then
				continue
			end
			userIdSet[userId] = true
			local callingParticipant = getCallingParticipant(callingState, userId) -- inferred equivalent call

			local role
			if call and call.initiatorUserId ~= 0 then
				role = call.initiatorUserId == userId and "caller" or "callee"
			else
				role = callingState and callingState.direction == "INCOMING" and "caller" or "callee"
			end

			local status = ""
			if call then
				for _, participant in call.participants do
					if participant.userId == userId then
						status = participant.status.Name
						break
					end
				end
			end
			if status == "" and callingParticipant and type(callingParticipant.status) == "string" then
				status = callingParticipant.status
			end

			table.insert(bugBashParticipants, {
				userId = userId,
				name = getName(callingParticipant, userId),
				role = role,
				status = status,
				callId = item.callId,
			})
		end
	end

	return bugBashParticipants
end

return getBugBashParticipants