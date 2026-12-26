local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local getCreatorCreditUsageImpressionParameters = require(BuildExperience.Telemetry.getCreatorCreditUsageImpressionParameters)

local function getTarget(p)
	return (p.getParam("target"))
end

local function getSubagentTaskState(p)
	return (p.getParam("subagentTaskState"))
end

local function getSubagentTaskGroupName(p)
	return (p.getParam("subagentTaskGroupName"))
end

local function getInitialPrompt(player)
	return (player.getParam("initialPrompt"))
end

local function getShouldDismissOnBack(p): boolean
	return p.getParam("dismissOnBack") == true
end

local function getUsageEntryContext(p)
	return (p.getParam("entryContext"))
end

return {
	BUILD_HOME_SCREEN = "BuildHome",
	BUILD_CHAT_SCREEN = "BuildChat",
	getTarget = getTarget,
	getSubagentTaskState = getSubagentTaskState,
	getSubagentTaskGroupName = getSubagentTaskGroupName,
	getInitialPrompt = getInitialPrompt,
	getShouldDismissOnBack = getShouldDismissOnBack,
	getUsageEntryContext = getUsageEntryContext,
}