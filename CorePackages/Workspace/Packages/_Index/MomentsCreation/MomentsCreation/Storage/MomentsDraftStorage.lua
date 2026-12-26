local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")
local Players = game:GetService("Players")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsTypes = require(parent.MomentsTypes)
local MomentsDraftSerializer = require(MomentsCreation.Utils.MomentsDraftSerializer)
local getLocalUserId = require(MomentsCreation.Utils.getLocalUserId)
local FailureReason = require(MomentsCreation.Enums.FailureReason)

local result = require(parent.Loggers).Logger:new("Moments.DraftStorage")

local defineFastInt = game:DefineFastInt("MomentDraftTTLDays", 14)

local v = defineFastInt * 24 * 60 * 60 * 1000

local function save(data)
	local localUserId = getLocalUserId(Players)
	if localUserId == nil then
		result:debug("event=save_skipped reason=no_local_player")
		return false
	end

	local v = {
		userId = localUserId,
		captureRef = data.captureRef,
		description = data.description,
		commentsEnabled = data.commentsEnabled,
		edits = data.edits,
		lastSaveTime = DateTime.now().UnixTimestampMillis,
	}

	local success, result2 = pcall(function()
		local serialized = MomentsDraftSerializer.serialize(v)
		AppStorageService:SetItem("MomentsDraftStorage", HttpService:JSONEncode(serialized))
		AppStorageService:Flush()
	end)

	if not success then
		result:error("event=save_failed reason=app_storage_write_error error={}", tostring(result2))
	end

	return success
end

local function clear() -- 4 equivalent calls inferred from this helper
	pcall(function()
		AppStorageService:SetItem("MomentsDraftStorage", "")
		AppStorageService:Flush()
	end)
end

local function load()
	local localUserId = getLocalUserId(Players)
	if localUserId == nil then
		result:debug("event=load_failed reason=no_local_player")
		return nil, nil
	end

	local success, result2 = pcall(function()
		return AppStorageService:GetItem("MomentsDraftStorage")
	end)
	if not success then
		result:debug("event=load_failed reason=app_storage_read_error")
		return nil, nil
	end
	if result2 == nil or result2 == "" then
		return nil, nil
	end

	local success2, result3 = pcall(function()
		return HttpService:JSONDecode(result2)
	end)
	if not success2 or type(result3) ~= "table" then
		clear() -- inferred equivalent call
		return nil, FailureReason.CorruptShape
	end

	local deserialized = MomentsDraftSerializer.deserialize(result3)
	if deserialized == nil then
		clear() -- inferred equivalent call
		return nil, FailureReason.CorruptShape
	end

	if deserialized.userId ~= localUserId then
		clear() -- inferred equivalent call
		return nil, FailureReason.WrongUser
	end

	if DateTime.now().UnixTimestampMillis - deserialized.lastSaveTime > v then
		clear() -- inferred equivalent call
		return nil, FailureReason.ExpiredDraft
	end

	return deserialized, nil
end

return {
	save = save,
	load = load,
	clear = clear,
}