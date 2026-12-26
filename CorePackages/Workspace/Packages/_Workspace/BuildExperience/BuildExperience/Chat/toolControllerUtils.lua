local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Promise = require(parent.Promise)

local chatConstants = require(script.Parent.chatConstants)
local downloadGeneratedImageAsync = require(BuildExperience.utils.downloadGeneratedImageAsync)
local monetizationFailureCauses = require(BuildExperience.utils.monetizationFailureCauses)

local function awaitRequestState(callback, timeout: number)
	while callback(false).status == "pending" do
		if os.clock() >= timeout then
			return callback(false)
		end
		task.wait()
	end
	return callback(false)
end

local function isConversationGone(p: number?): boolean
	return p == CreatorAgentChat.ErrorCodes.NotFound or p == CreatorAgentChat.ErrorCodes.Gone
end

local function getToolCallOrder(p, toolCallId: string)
	for k, activityItem in p.activityItems do
		if activityItem.kind == "tool_call" and activityItem.toolCallId == toolCallId then
			return k
		end
	end

	local keys = {}
	for key in p.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)
	for k, key in keys do
		if key == toolCallId then
			return k
		end
	end

	return 0
end

local function withGeneratedImage(p: number?, p2: string, callback)
	if p == nil then
		return callback(nil)
	end
	local timeout = downloadGeneratedImageAsync(p):timeout(
		chatConstants.CAS_RPC_TIMEOUT_SECONDS,
		monetizationFailureCauses.MESSAGES.imagePreparing
	)
	return timeout:andThen(callback, function(value)
		local v
		if typeof(value) == "string" and monetizationFailureCauses.classify(value) ~= nil then
			v = value
		else
			v = monetizationFailureCauses.MESSAGES.imageFailed
		end

		return Promise.reject({ errorMessage = `{p2} {v}`, retryable = true })
	end)
end

return {
	awaitRequestState = awaitRequestState,
	isConversationGone = isConversationGone,
	getToolCallOrder = getToolCallOrder,
	withGeneratedImage = withGeneratedImage,
}