local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local SduiConstants = require(script.Parent.SduiConstants)

local function isBlankPayload(value): boolean -- 1 equivalent call inferred from this helper
	if value == nil then
		return true
	elseif typeof(value) == "string" then
		return string.match(value, "^%s*$") ~= nil
	elseif typeof(value) == "table" then
		return next(value) == nil
	end
	return false
end

local function seedConversationTopModalSduiPayload(value, p: string)
	local conversationTopModalConfigKey = SduiConstants.getConversationTopModalConfigKey(p)
	local sduiApiStore = getSduiApiStore()
	if isBlankPayload(value) then -- inferred equivalent call
		sduiApiStore.clearConfigEntries(conversationTopModalConfigKey)
		return
	end

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local partyChatResponse = ServiceContractsProto.apppageplatform.partychat.party_chat.PartyChatResponse
	local decodedResponse = partyChatResponse.jsonDecode(value)

	sduiApiStore.seedFromDecodedResponse({
		surfaceKey = SduiConstants.SurfaceKey,
		configKey = conversationTopModalConfigKey,
		decodedResponse = decodedResponse,
		loadTimer = SduiLoadTimer.createLoadTimer(SduiConstants.SurfaceKey),
		apiProto = partyChatResponse,
		replace = true,
	})
end

return seedConversationTopModalSduiPayload