local BuildExperience = script:FindFirstAncestor("BuildExperience")
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local phaseSet = {
	creating = true,
	processing = true,
	created = true,
	active = true,
	retryable_error = true,
	outcome_unknown = true,
	payment_required = true,
	failed = true,
}

local function isNonemptyString(value): boolean -- 9 equivalent calls inferred from this helper
	return type(value) == "string" and value ~= ""
end

local function isCount(value): boolean -- 10 equivalent calls inferred from this helper
	return type(value) == "number" and value >= 0 and value < math.huge and value % 1 == 0
end

local function isRecord(data, sessionId: string, toolCallId: string)
	if type(data) ~= "table" then
		return false
	end
	local v = data.sessionId == sessionId
		and data.toolCallId == toolCallId
		and isNonemptyString(sessionId) -- inferred equivalent call
		and isNonemptyString(toolCallId) -- inferred equivalent call
		and isCount(data.universeId) -- inferred equivalent call
		and data.universeId > 0
		and isNonemptyString(data.idempotencyKey) -- inferred equivalent call
		and (data.campaignOption == nil or isNonemptyString(data.campaignOption)) -- inferred equivalent call
		and (data.fundingType == "free" or data.fundingType == "paid")
		and (
			data.durationDays == nil and data.displayAmountRobux == nil
			or isCount(data.durationDays) and data.durationDays > 0 and isCount(data.displayAmountRobux) -- inferred equivalent call
		)
		and type(data.phase) == "string"
		and phaseSet[data.phase] == true
	if v then
		local v2
		if data.phase == "active" or data.phase == "created" then
			v2 = isNonemptyString(data.campaignId) -- inferred equivalent call
		else
			v2 = data.campaignId == nil
		end
		v = v2
			and (data.campaignStatus == nil or isNonemptyString(data.campaignStatus)) -- inferred equivalent call
			and (
				data.lastErrorCode == nil
				or type(data.lastErrorCode) == "string"
				or type(data.lastErrorCode) == "number" and math.abs(data.lastErrorCode) < math.huge
			)
			and (data.lastErrorMessage == nil or type(data.lastErrorMessage) == "string")
			and isCount(data.createdAtMs) -- inferred equivalent call
			and isCount(data.updatedAtMs) -- inferred equivalent call
			and data.updatedAtMs >= data.createdAtMs
	end

	return v
end

local function readRecord(p) -- 4 equivalent calls inferred from this helper
	local clone = table.clone(p)

	if clone.phase == "active" then
		clone.phase = "created"
	end
	return clone
end

local function isDurableAttempt(data)
	return isCount(data.userId) -- inferred equivalent call
		and data.userId > 0
		and isCount(data.attemptStartedAtMs) -- inferred equivalent call
		and type(data.hasAmbiguousFailure) == "boolean"
		and (data.campaignOption == "feedback" or data.campaignOption == "plays")
		and data.durationDays ~= nil
		and data.displayAmountRobux ~= nil
end

local function sameAttempt(a, b): boolean
	return a.userId == b.userId
		and a.universeId == b.universeId
		and a.idempotencyKey == b.idempotencyKey
		and a.campaignOption == b.campaignOption
		and a.fundingType == b.fundingType
		and a.durationDays == b.durationDays
		and a.displayAmountRobux == b.displayAmountRobux
		and a.createdAtMs == b.createdAtMs
		and a.attemptStartedAtMs == b.attemptStartedAtMs
end

local function readNamespace(p)
	local adCampaignCards = p.adCampaignCards
	if adCampaignCards == nil then
		return { sessions = {} }, nil
	end
	if type(adCampaignCards) ~= "table" or type(adCampaignCards.sessions) ~= "table" then
		return nil, "malformed_storage"
	end
	return adCampaignCards, nil
end

local function createAdCampaignCardStorage(p)
	local function readData() -- 4 equivalent calls inferred from this helper
		local success, result, v = pcall(p.readData)
		return success and result == true, v
	end
	local function writeData(p2) -- 3 equivalent calls inferred from this helper
		local success, result = pcall(p.writeData, p2)
		return success and result == true
	end
	local v
	local valuesByKey = {}

	local dict = {}

	local dict2 = {}

	local function beforeUnsentPreflight(key: string, key2: string, data)
		local v = if dict2[key] ~= nil then dict2[key][key2] else nil
		if v ~= nil and data ~= nil then
			local staged = v.staged

			if
				sameAttempt(staged, data)
				and data.phase == staged.phase
				and data.updatedAtMs == staged.updatedAtMs
				and data.hasAmbiguousFailure == staged.hasAmbiguousFailure
				and data.lastErrorCode == staged.lastErrorCode
			then
				return v.previous, true
			end
		end
		return data, false
	end

	local function load() -- 2 equivalent calls inferred from this helper
		if v ~= nil then
			return v, nil
		end
		local data, v2 = readData() -- inferred equivalent call
		if not data then
			return nil, "storage_unavailable"
		end
		local namespace, v3 = readNamespace(v2)
		v = namespace
		return namespace, v3
	end

	local function get(sessionId: string, toolCallId: string)
		local v = if valuesByKey[sessionId] ~= nil then valuesByKey[sessionId][toolCallId] else nil
		if v ~= nil then
			return { isAvailable = true, isPersisted = false, record = readRecord(v) } -- inferred equivalent call
		end
		local v2 = if dict[sessionId] ~= nil then dict[sessionId][toolCallId] else nil
		if v2 ~= nil then
			return { isAvailable = true, isPersisted = false, record = readRecord(v2) } -- inferred equivalent call
		end
		local v3, errorCode = load() -- inferred equivalent call
		if v3 == nil or not isNonemptyString(sessionId) or not isNonemptyString(toolCallId) then -- inferred equivalent call
			return { isAvailable = false, isPersisted = false, errorCode = errorCode or "invalid_identity" }
		end
		local session = v3.sessions[sessionId]
		if session ~= nil and type(session) ~= "table" then
			return { isAvailable = false, isPersisted = false, errorCode = "malformed_session" }
		end
		local v4 = if session ~= nil then session[toolCallId] else nil
		if
			v4 ~= nil
			and (
				not isRecord(v4, sessionId, toolCallId)
				or FFlagBuildAgentAdCampaignCard and v4.userId ~= nil and not isDurableAttempt(v4)
			)
		then
			return { isAvailable = false, isPersisted = false, errorCode = "malformed_record" }
		end

		local v5 = false
		if FFlagBuildAgentAdCampaignCard then
			v4, v5 = beforeUnsentPreflight(sessionId, toolCallId, v4)
		end
		return {
			isAvailable = true,
			isPersisted = not v5,
			record = if v4 ~= nil then readRecord(v4) else nil, -- inferred equivalent call
		}
	end

	local function list(key: string)
		if not isNonemptyString(key) then -- inferred equivalent call
			return { isAvailable = false, records = {}, errorCode = "invalid_identity" }
		end

		local v, errorCode = load() -- inferred equivalent call
		local session = if v ~= nil then v.sessions[key] else nil
		if session ~= nil and type(session) ~= "table" then
			errorCode = "malformed_session"
			session = nil
		end
		local clone = if session ~= nil then table.clone(session) else {}
		for k, v2 in dict[key] or {} do
			clone[k] = v2
		end
		for k, v2 in valuesByKey[key] or {} do
			clone[k] = v2
		end
		local records = {}
		for k, data in clone do
			if
				not (
					isRecord(data, key, k)
					and (not FFlagBuildAgentAdCampaignCard or data.userId == nil or isDurableAttempt(data))
				)
			then
				continue
			end

			local v2 = data
			if FFlagBuildAgentAdCampaignCard then
				v2 = beforeUnsentPreflight(key, k, data)
			end
			if v2 ~= nil then
				table.insert(records, readRecord(v2)) -- inferred equivalent call
			end
		end

		table.sort(records, function(a, b): boolean
			if a.createdAtMs ~= b.createdAtMs then
				return a.createdAtMs < b.createdAtMs
			end
			return a.toolCallId < b.toolCallId
		end)
		return { isAvailable = errorCode == nil, records = records, errorCode = errorCode }
	end

	local function retryWrites(): boolean
		if next(valuesByKey) == nil then
			return true
		end
		local data, v2 = readData() -- inferred equivalent call
		if not data then
			return false
		end
		local namespace = readNamespace(v2)
		if namespace == nil then
			return false
		end
		local clone = table.clone(namespace)
		clone.sessions = table.clone(namespace.sessions)
		local valuesByKey2 = {}
		local flag = false
		for k, value in valuesByKey do
			local session = clone.sessions[k]
			if session ~= nil and type(session) ~= "table" then
				valuesByKey2[k] = {}
				for k2 in value do
					valuesByKey2[k][k2] = true
				end
			else
				local clone2 = if session ~= nil then table.clone(session) else {}
				for k2, v3 in value do
					local data2 = clone2[k2]
					if data2 ~= nil and not isRecord(data2, k, k2) then
						valuesByKey2[k] = valuesByKey2[k] or {}
						valuesByKey2[k][k2] = true
					elseif
						data2 ~= nil
						and (
							data2.universeId ~= v3.universeId
							or data2.updatedAtMs > v3.updatedAtMs
							or data2.campaignId ~= nil and data2.campaignId ~= v3.campaignId
							or FFlagBuildAgentAdCampaignCard and v3.userId ~= nil and not sameAttempt(data2, v3)
						)
					then
						valuesByKey2[k] = valuesByKey2[k] or {}
						valuesByKey2[k][k2] = true
					else
						clone2[k2] = table.clone(v3)
						flag = true
					end
				end
				clone.sessions[k] = clone2
			end
		end
		for k, value in valuesByKey2 do
			for k2 in value do
				local v3 = dict[k] or {}
				v3[k2] = table.clone(valuesByKey[k][k2])
				dict[k] = v3
				valuesByKey[k][k2] = nil
			end
			if next(valuesByKey[k]) == nil then
				valuesByKey[k] = nil
			end
		end
		if not flag then
			return next(valuesByKey2) == nil
		end
		local clone2 = table.clone(v2)
		clone2.adCampaignCards = clone
		if not writeData(clone2) then -- inferred equivalent call
			return false
		end
		v = clone
		table.clear(valuesByKey)
		return next(valuesByKey2) == nil
	end

	local function retain(data)
		if not isRecord(data, data.sessionId, data.toolCallId) then
			return false, false
		end
		local value = valuesByKey[data.sessionId] or {}
		value[data.toolCallId] = table.clone(data)
		valuesByKey[data.sessionId] = value
		local result = retryWrites()
		return result, true
	end

	local function confirm(data)
		if not isRecord(data, data.sessionId, data.toolCallId) or data.phase ~= "created" then
			return false, false
		end
		local result = get(data.sessionId, data.toolCallId)
		local record = result.record
		if FFlagBuildAgentAdCampaignCard and data.userId ~= nil then
			if not isDurableAttempt(data) then
				return false, false
			end

			if record == nil and not result.isAvailable then
				return retain(data)
			end
			if record == nil or not sameAttempt(record, data) then
				return false, false
			end
		end
		if record ~= nil and record.campaignId ~= nil then
			if record.campaignId == data.campaignId then
				local result2 = retryWrites()
				return result2 and get(data.sessionId, data.toolCallId).isPersisted, false
			end
			return false, false
		end

		return retain(data)
	end

	local function saveAttempt(staged, idempotencyKey: string?): boolean
		if
			not isRecord(staged, staged.sessionId, staged.toolCallId)
			or not isDurableAttempt(staged)
			or staged.campaignId ~= nil
		then
			return false
		end

		local result = get(staged.sessionId, staged.toolCallId)
		if result.record ~= nil and result.record.campaignId ~= nil then
			return false
		end
		local data, v2 = readData() -- inferred equivalent call
		local namespace = if data then readNamespace(v2) else nil
		if namespace == nil then
			return false
		end
		local session = namespace.sessions[staged.sessionId]
		if session ~= nil and type(session) ~= "table" then
			return false
		end
		local v3 = if session ~= nil then session[staged.toolCallId] else nil
		if
			v3 ~= nil
			and (
				not isRecord(v3, staged.sessionId, staged.toolCallId)
				or not isDurableAttempt(v3)
				or v3.campaignId ~= nil
				or v3.userId ~= staged.userId
				or v3.universeId ~= staged.universeId
			)
		then
			return false
		end

		v3 = beforeUnsentPreflight(staged.sessionId, staged.toolCallId, v3)
		if v3 ~= nil then
			if v3.idempotencyKey == staged.idempotencyKey then
				local isCreating = staged.idempotencyKey == staged.toolCallId
					and idempotencyKey == v3.idempotencyKey
					and not v3.hasAmbiguousFailure
					and (v3.phase == "failed" or v3.phase == "payment_required")
					and staged.phase == "creating"

				if
					not sameAttempt(v3, staged) and not isCreating
					or v3.hasAmbiguousFailure and not staged.hasAmbiguousFailure
				then
					return false
				end
			elseif
				v3.idempotencyKey ~= idempotencyKey
				or v3.hasAmbiguousFailure
				or v3.phase ~= "failed" and v3.phase ~= "payment_required"
			then
				return false
			end
		elseif idempotencyKey ~= nil and idempotencyKey ~= staged.idempotencyKey then
			return false
		end
		local clone = table.clone(namespace)
		clone.sessions = table.clone(namespace.sessions)
		local clone2 = table.clone(session or {})
		clone2[staged.toolCallId] = table.clone(staged)
		clone.sessions[staged.sessionId] = clone2
		local clone3 = table.clone(v2)
		clone3.adCampaignCards = clone
		v = nil
		if not writeData(clone3) then -- inferred equivalent call
			if staged.phase == "creating" then
				local v4 = dict2[staged.sessionId] or {}
				v4[staged.toolCallId] = {
					staged = table.clone(staged),
					previous = if v3 ~= nil then table.clone(v3) else nil,
				}
				dict2[staged.sessionId] = v4
			end
			return false
		end
		if dict2[staged.sessionId] ~= nil then
			dict2[staged.sessionId][staged.toolCallId] = nil
		end
		v = clone
		return true
	end

	local function prune(data): (boolean, boolean)
		if
			next(valuesByKey) ~= nil
			or not isCount(data.nowMs) -- inferred equivalent call
			or not isCount(data.retentionMs) -- inferred equivalent call
			or not isCount(data.maxRecords) -- inferred equivalent call
		then
			return false, false
		end
		local data2, v2 = readData() -- inferred equivalent call
		if not data2 then
			return false, false
		end
		local namespace = readNamespace(v2)
		if namespace == nil then
			return false, false
		end
		local list2 = {}
		local count = 0
		for k, session in namespace.sessions do
			if type(session) ~= "table" then
				continue
			end
			local loadedToolCallId = data.loadedToolCallIdsBySession[k]
			for k2, data3 in session do
				if not isRecord(data3, k, k2) or data3.universeId ~= data.universeId then
					continue
				end
				count += 1
				local flag = data3.campaignId ~= nil
					and data.settledCampaignIds[data3.campaignId] == true
					and loadedToolCallId ~= nil
					and not loadedToolCallId[k2]

				if data.nowMs - data3.updatedAtMs > data.retentionMs and flag then
					table.insert(list2, data3)
				end
			end
		end
		if count <= data.maxRecords or #list2 == 0 then
			return true, false
		end
		table.sort(list2, function(a, b): boolean
			if a.updatedAtMs ~= b.updatedAtMs then
				return a.updatedAtMs < b.updatedAtMs
			end
			if a.sessionId ~= b.sessionId then
				return a.sessionId < b.sessionId
			end
			return a.toolCallId < b.toolCallId
		end)
		local clone = table.clone(namespace)
		clone.sessions = table.clone(namespace.sessions)
		for i = 1, math.min(count - data.maxRecords, #list2) do
			local item = list2[i]
			local clone2 = table.clone(clone.sessions[item.sessionId])
			clone2[item.toolCallId] = nil
			clone.sessions[item.sessionId] = clone2
		end
		local clone2 = table.clone(v2)
		clone2.adCampaignCards = clone
		if not writeData(clone2) then -- inferred equivalent call
			return false, false
		end
		v = clone
		return true, true
	end

	return {
		get = get,
		list = list,
		confirm = confirm,
		saveAttempt = saveAttempt,
		hasPendingWrites = function(): boolean
			return next(valuesByKey) ~= nil
		end,
		retryWrites = retryWrites,
		prune = prune,
		reset = function()
			v = nil
			table.clear(valuesByKey)
			table.clear(dict)
			table.clear(dict2)
		end,
	}
end

return createAdCampaignCardStorage