game:DefineFastInt("CreatorAgentChatRpcTimeoutSeconds", 30)
game:DefineFastInt("CreatorAgentChatRtnIdleFallbackSeconds", 10)
game:DefineFastInt("CreatorAgentChatRtnSequenceGapFallbackSeconds", 10)
game:DefineFastInt("CreatorAgentChatPollMinIntervalSeconds", 2)
game:DefineFastInt("CreatorAgentChatPollMaxIntervalSeconds", 30)
game:DefineFastInt("CreatorAgentChatPollBackoffMultiplier", 2)
game:DefineFastInt("CreatorAgentChatMaxReconciliationHistoryPages", 3)
game:DefineFastInt("CreatorAgentChatMaxCachedSessionHistories", 5)
game:DefineFastInt("CreatorAgentChatPrefetchHistoryPagesOnRefresh", 1)

local function getRpcTimeoutSeconds()
	return game:GetFastInt("CreatorAgentChatRpcTimeoutSeconds")
end

local function getRtnIdleFallbackSeconds()
	return game:GetFastInt("CreatorAgentChatRtnIdleFallbackSeconds")
end

local function getRtnSequenceGapFallbackSeconds()
	return game:GetFastInt("CreatorAgentChatRtnSequenceGapFallbackSeconds")
end

local function getPollMinIntervalSeconds()
	return game:GetFastInt("CreatorAgentChatPollMinIntervalSeconds")
end

local function getPollMaxIntervalSeconds()
	return game:GetFastInt("CreatorAgentChatPollMaxIntervalSeconds")
end

local function getPollBackoffMultiplier()
	return game:GetFastInt("CreatorAgentChatPollBackoffMultiplier")
end

local function getMaxReconciliationHistoryPages()
	return game:GetFastInt("CreatorAgentChatMaxReconciliationHistoryPages")
end

local function getMaxCachedSessionHistories()
	return game:GetFastInt("CreatorAgentChatMaxCachedSessionHistories")
end

local function getPrefetchHistoryPagesOnRefresh()
	return game:GetFastInt("CreatorAgentChatPrefetchHistoryPagesOnRefresh")
end

return {
	getRpcTimeoutSeconds = getRpcTimeoutSeconds,
	getRtnIdleFallbackSeconds = getRtnIdleFallbackSeconds,
	getRtnSequenceGapFallbackSeconds = getRtnSequenceGapFallbackSeconds,
	getPollMinIntervalSeconds = getPollMinIntervalSeconds,
	getPollMaxIntervalSeconds = getPollMaxIntervalSeconds,
	getPollBackoffMultiplier = getPollBackoffMultiplier,
	getMaxReconciliationHistoryPages = getMaxReconciliationHistoryPages,
	getMaxCachedSessionHistories = getMaxCachedSessionHistories,
	getPrefetchHistoryPagesOnRefresh = getPrefetchHistoryPagesOnRefresh,
}