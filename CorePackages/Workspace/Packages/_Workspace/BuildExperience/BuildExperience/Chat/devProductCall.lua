local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local chatTypes = require(script.Parent.chatTypes)
local localToolSteps = require(script.Parent.localToolSteps)
local unifiedMonetizationTool = require(script.Parent.unifiedMonetizationTool)

local StudioManageDevProductTool = CreatorAgentChat.StudioManageDevProductTool
local StudioManageGamePassTool = CreatorAgentChat.StudioManageGamePassTool
local StudioManageSubscriptionTool = CreatorAgentChat.StudioManageSubscriptionTool
local StudioManageMonetizationTool = CreatorAgentChat.StudioManageMonetizationTool

local function fromDevProduct(input) -- 2 equivalent calls inferred from this helper
	return {
		action = input.action,
		name = input.name,
		description = input.description,
		priceInRobux = input.priceInRobux,
		productId = input.productId,
		imageAssetId = input.imageAssetId,
	}
end

local function asksToGoLive(input): boolean -- 2 equivalent calls inferred from this helper
	return input.createAndGoLive == true
end

local function fromGamePass(input)
	if asksToGoLive(input) then -- inferred equivalent call
		return nil
	end
	return {
		action = input.action,
		name = input.name,
		description = input.description,
		priceInRobux = input.priceInRobux,
		imageAssetId = input.imageAssetId,
		itemKind = "gamePass",
		itemId = if input.gamePassId ~= nil then tostring(input.gamePassId) else nil,
	}
end

local function fromSubscription(input)
	if asksToGoLive(input) then -- inferred equivalent call
		return nil
	end
	return {
		action = input.action,
		name = input.name,
		description = input.description,
		priceInRobux = input.priceInRobux,
		imageAssetId = input.imageAssetId,
		productType = input.productType,
		cancelRenewals = input.cancelRenewals,
		itemKind = "subscription",
		itemId = input.subscriptionId,
	}
end

local function fromMonetization(rawInput)
	local kind = StudioManageMonetizationTool.resolveKind(rawInput)
	local tool = if kind ~= nil then unifiedMonetizationTool.toolsByKind[kind] else nil
	local input = if tool ~= nil then tool.parseInput(rawInput) else nil
	if input == nil then
		return nil
	end
	if kind == "gamePass" then
		return fromGamePass(input)
	end
	if kind == "subscription" then return fromSubscription(input) end
	return fromDevProduct(input) -- inferred equivalent call
end

local function getFields(p)
	local devProductToolName = localToolSteps.getDevProductToolName(p)
	if devProductToolName == nil or p == nil then
		return nil
	end
	local rawInput = p.rawInput
	if devProductToolName == "manage_monetization" then
		return if StudioManageMonetizationTool ~= nil then fromMonetization(rawInput) else nil
	elseif devProductToolName == "manage_game_pass" then
		local input = if StudioManageGamePassTool ~= nil then StudioManageGamePassTool.parseInput(rawInput) else nil
		return if input ~= nil then fromGamePass(input) else nil
	elseif devProductToolName == "manage_subscription" then
		local input
		if StudioManageSubscriptionTool ~= nil then
			input = StudioManageSubscriptionTool.parseInput(rawInput)
		end

		return if input ~= nil then fromSubscription(input) else nil
	end
	local manageDevProductInput = StudioManageDevProductTool.parseManageDevProductInput(rawInput)
	if manageDevProductInput ~= nil then
		return fromDevProduct(manageDevProductInput) -- inferred equivalent call
	end
	return nil
end

return { getFields = getFields }