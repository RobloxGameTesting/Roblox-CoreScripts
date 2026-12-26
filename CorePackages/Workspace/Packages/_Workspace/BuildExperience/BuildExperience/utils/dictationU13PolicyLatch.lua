local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local buildAppStorageKey = game:GetEngineFeature("BuildAppStorageKey")

local BuildAppStorage = if buildAppStorageKey then require(BuildExperience.Storage.BuildAppStorage) else nil

local userKeySet = {}

local function getUserKey() -- 2 equivalent calls inferred from this helper
	return LocalUserIdStore.getCurrentUserId(false) or ""
end

local DictationU13PolicyLatch = {}

function DictationU13PolicyLatch.hasBeenTold()
	local userKey = getUserKey() -- inferred equivalent call
	if userKeySet[userKey] == true then
		return true
	end
	return buildAppStorageKey and userKey ~= "" and BuildAppStorage.getDictationU13PolicyShown(userKey)
end
function DictationU13PolicyLatch.markTold()
	local userKey = getUserKey() -- inferred equivalent call
	userKeySet[userKey] = true
	if buildAppStorageKey and userKey ~= "" then
		BuildAppStorage.setDictationU13PolicyShown(userKey)
	end
end

function DictationU13PolicyLatch.reset()
	userKeySet = {}
end

return DictationU13PolicyLatch