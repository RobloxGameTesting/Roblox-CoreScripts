local SessionService = game:GetService("SessionService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local String = LuauPolyfill.String

local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SessionType = RobloxAppSessionization.SessionType

local defineFastString = game:DefineFastString("AppChatSessionName", "ChatPage")

local count = 0
local count2 = 0

local ChatSessionRefCount = {}

local function createL3Session(object)
	local level2a = SessionType.StructuralIdentifier.Level2a
	if object:SessionExists(level2a) then
		object:SetSession(level2a, defineFastString, defineFastString)

		local sessionTag = object:GetSessionTag(level2a)

		if game:GetEngineFeature("SessionGetSessionID") and String.startsWith(sessionTag, "ingame") then
			local sessionID = object:GetSessionID(level2a)
			object:SetMetadata(defineFastString, "InGameSessionId", sessionID)
		end
	end
end

local function destroyL3Session(object) -- 1 equivalent call inferred from this helper
	if object:SessionExists(defineFastString) then
		object:RemoveSession(defineFastString)
	end
end

function ChatSessionRefCount.acquire(p)
	local object = p or SessionService

	if count2 > 0 then
		count2 -= 1
	else
		count += 1
		if count == 1 then
			createL3Session(object)
		end
	end
end

function ChatSessionRefCount.release(p)
	local object = p or SessionService
	count -= 1
	if count == 0 then
		destroyL3Session(object) -- inferred equivalent call
	end
end

function ChatSessionRefCount.reserve(p)
	local object = p or SessionService
	count2 += 1
	count += 1
	if count == 1 then
		createL3Session(object)
	end
end

function ChatSessionRefCount.getCount()
	return count
end

function ChatSessionRefCount.getReservations()
	return count2
end

function ChatSessionRefCount._resetForTesting()
	count = 0
	count2 = 0
end

return ChatSessionRefCount