local BuildExperience = script:FindFirstAncestor("BuildExperience")

local parent = BuildExperience.Parent
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local SharedFlags = require(parent.SharedFlags)

local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildExperienceManageGamePass = SharedFlags.FFlagBuildExperienceManageGamePass
local FFlagBuildExperienceManageSubscription = SharedFlags.FFlagBuildExperienceManageSubscription

local unifiedMonetizationTool = require(script.Parent.unifiedMonetizationTool)

local StudioAskUserTool = CreatorAgentChat.StudioAskUserTool
local StudioManageDevProductTool = CreatorAgentChat.StudioManageDevProductTool
local StudioManageGamePassTool = CreatorAgentChat.StudioManageGamePassTool
local StudioManageSubscriptionTool = CreatorAgentChat.StudioManageSubscriptionTool
local StudioProposePlanTool = CreatorAgentChat.StudioProposePlanTool

local function isWaitingOnMonetizationApproval(p, p2, requestInTurnState, input, getActionKind)
	local clone = table.clone(p2)
	while true do
		local v, v2 = requestInTurnState(p, clone)
		if v == nil then
			return false
		end

		local result = input(v2)
		if result ~= nil and getActionKind(result.action) == "mutation" then
			return true
		end

		clone[v] = true
	end
end

local function isWaitingOnDevProductApproval(a, b) -- 1 equivalent call inferred from this helper
	return isWaitingOnMonetizationApproval(
		a,
		b,
		StudioManageDevProductTool.findManageDevProductRequestInTurnState,
		StudioManageDevProductTool.parseManageDevProductInput,
		StudioManageDevProductTool.getActionKind
	)
end

local function isWaitingOnGamePassApproval(a, b) -- 1 equivalent call inferred from this helper
	return isWaitingOnMonetizationApproval(
		a,
		b,
		StudioManageGamePassTool.findRequestInTurnState,
		StudioManageGamePassTool.parseInput,
		StudioManageGamePassTool.getActionKind
	)
end

local function isWaitingOnSubscriptionApproval(a, b) -- 1 equivalent call inferred from this helper
	return isWaitingOnMonetizationApproval(
		a,
		b,
		StudioManageSubscriptionTool.findRequestInTurnState,
		StudioManageSubscriptionTool.parseInput,
		StudioManageSubscriptionTool.getActionKind
	)
end

local function isWaitingOnUnifiedApproval(a, b): boolean
	for _, tool in unifiedMonetizationTool.toolsByKind do
		if isWaitingOnMonetizationApproval(
			a,
			b,
			tool.findRequestInTurnState,
			tool.parseInput,
			tool.getActionKind
		) then
			return true
		end
	end

	return false
end

local function isWaitingOnUserInput(a, b)
	local _, v = StudioAskUserTool.findQuestionsInTurnState(a, b)
	if v ~= nil then
		return true
	end

	local _, v2 = StudioProposePlanTool.findPlanInTurnState(a, b)
	if v2 ~= nil then
		return true
	end

	if unifiedMonetizationTool.isEnabled then
		return isWaitingOnUnifiedApproval(a, b)
	end

	if FFlagBuildExperienceManageDevProduct and isWaitingOnDevProductApproval(a, b) then -- inferred equivalent call
		return true
	end

	if
		FFlagBuildExperienceManageGamePass
		and FFlagBuildExperienceManageDevProduct
		and isWaitingOnGamePassApproval(a, b) -- inferred equivalent call
	then
		return true
	end

	return FFlagBuildExperienceManageSubscription
		and FFlagBuildExperienceManageDevProduct
		and isWaitingOnSubscriptionApproval(a, b) -- inferred equivalent call
end

return isWaitingOnUserInput