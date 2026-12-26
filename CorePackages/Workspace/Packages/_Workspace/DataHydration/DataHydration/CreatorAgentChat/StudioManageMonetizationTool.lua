local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local types = require(script.Parent.types)
local monetizationClientTool = require(script.Parent.monetizationClientTool)
local FFlagCreatorAgentChatMonetizationOneConsent = require(script.Parent.FFlagCreatorAgentChatMonetizationOneConsent)

local FFlagBuildExperienceRemoveDevProductPriceCap = require(parent.SharedFlags).FFlagBuildExperienceRemoveDevProductPriceCap

local FFlagBuildExperienceGamePassRemoveFromInventory = require(parent.SharedFlags).FFlagBuildExperienceGamePassRemoveFromInventory
local StudioManageDevProductTool = require(script.Parent.StudioManageDevProductTool)
local StudioManageGamePassTool = require(script.Parent.StudioManageGamePassTool)
local StudioManageSubscriptionTool = require(script.Parent.StudioManageSubscriptionTool)

local TOOL_NAME = StudioManageDevProductTool.TOOL_NAME
local MAXIMUM_SAFE_INTEGER = monetizationClientTool.MAXIMUM_SAFE_INTEGER

local description = "Per-kind ranges are checked on the client: developerProduct "
	.. (FFlagBuildExperienceRemoveDevProductPriceCap and "at least 1" or "1 through 100")
	.. ", gamePass 1 through 999,999,999, subscription at least 49."

local kinds = { "developerProduct", "gamePass", "subscription" }
local dict = {
	developerproduct = "developerProduct",
	gamepass = "gamePass",
	subscription = "subscription",
}

local byKind = {
	developerProduct = "productId",
	gamePass = "gamePassId",
	subscription = "subscriptionId",
}

local byKind2 = {
	developerProduct = { "gamePassId", "subscriptionId", "productType", "cancelRenewals", "createAndGoLive" },
	gamePass = { "productId", "subscriptionId", "productType", "cancelRenewals" },
	subscription = { "productId", "gamePassId" },
}

local function resolveKind(p) -- 2 equivalent calls inferred from this helper
	if typeof(p) ~= "table" or typeof(p.kind) ~= "string" then
		return nil
	end
	return dict[string.lower(p.kind)]
end

local function describeKindError(p): string
	if typeof(p) ~= "table" or p.kind == nil then
		return "kind is required: developerProduct, gamePass or subscription."
	end
	return ("Unsupported kind '%s'. Use developerProduct, gamePass or subscription."):format(tostring(p.kind))
end

local function findCrossKindError(p, kind: string): string?
	for _, text in byKind2[kind] do
		if p[text] ~= nil then
			local entry = byKind[kind]
			if string.sub(text, -2) == "Id" then
				return ("%s does not apply to kind=%s. Use %s."):format(text, kind, entry)
			end
			return ("%s does not apply to kind=%s."):format(text, kind)
		end
	end
	if kind ~= "subscription" and typeof(p.action) == "string" and string.lower(p.action) == "delete" then
		return "delete is only supported for kind=subscription."
	end

	if
		FFlagBuildExperienceGamePassRemoveFromInventory
		and kind ~= "gamePass"
		and typeof(p.action) == "string"
		and string.lower(p.action) == "removefrominventory"
	then
		return "removeFromInventory is only supported for kind=gamePass."
	end
	return nil
end

local function createLocalToolDefinition(enum)
	local set = {}
	for _, key in enum do
		set[key] = true
	end
	local gamePass = set.gamePass == true or set.subscription == true
	local enum2 = { "create", "list", "update", "activate", "deactivate" }
	if set.subscription then
		table.insert(enum2, "delete")
	end
	if FFlagBuildExperienceGamePassRemoveFromInventory and set.gamePass then
		table.insert(enum2, "removeFromInventory")
	end

	return {
		name = "manage_monetization",
		inputSchema = {
			type = "object",
			additionalProperties = false,
			required = { "kind", "action" },
			properties = {
				kind = { type = "string", enum = enum },
				action = { type = "string", enum = enum2 },
				name = { type = "string" },
				description = { type = "string" },
				priceInRobux = {
					type = "integer",
					minimum = 1,
					maximum = MAXIMUM_SAFE_INTEGER,
					description = description,
				},
				productId = if set.developerProduct then { type = "integer" } else nil,
				gamePassId =
					if set.gamePass then { type = "integer", minimum = 1, maximum = MAXIMUM_SAFE_INTEGER } else nil,

				subscriptionId = if set.subscription then { type = "string" } else nil,
				productType = if set.subscription
					then { type = "string", enum = { "consumable", "currency", "durable" } }
					else nil,

				cancelRenewals = if set.subscription then { type = "boolean" } else nil,
				imageAssetId = { type = "integer", minimum = 1, maximum = MAXIMUM_SAFE_INTEGER },
				createAndGoLive = if FFlagCreatorAgentChatMonetizationOneConsent and gamePass
					then {
						type = "boolean",
						description = "Only for create of a gamePass or subscription when the creator explicitly requests creation and going live in one approval. Creation stays off sale or inactive until a supported benefit is published and verified; custom or uncertain wiring stays off without another approval.",
					}
					else nil,
			},
		},
	}
end

local function parseDeveloperProduct(player)
	return StudioManageDevProductTool.parseManageDevProductInput(player), nil
end

local byKind3 = {
	developerProduct = parseDeveloperProduct,
	gamePass = function(p)
		return StudioManageGamePassTool.parseInput(p, true)
	end,
	subscription = StudioManageSubscriptionTool.parseInput,
}

local function withLegacyKind(p) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return p
	end
	local clone = table.clone(p)
	clone.kind = "developerProduct"
	return clone
end

local function forKind(kind: string, byKind)
	local function isKindEnabled(kind: string): boolean -- 1 equivalent call inferred from this helper
		return kind == "developerProduct" or byKind == nil or byKind[kind] == true
	end

	local function ownsRequest(p): boolean -- 1 equivalent call inferred from this helper
		local kind2 = resolveKind(p) -- inferred equivalent call
		if kind2 == nil then
			return kind == "developerProduct"
		elseif kind2 == kind then
			return true
		end
		return kind == "developerProduct" and not isKindEnabled(kind2) -- inferred equivalent call
	end
	local function findRequestInTurnState(p, p2)
		local clone = if p2 ~= nil then table.clone(p2) else {}

		while true do
			local requestInTurnState, v, v2, v3 = monetizationClientTool.findRequestInTurnState(
				p,
				"manage_monetization",
				clone
			)
			if requestInTurnState == nil then
				if kind ~= "developerProduct" then
					return nil, nil, nil, nil
				end

				local requestInTurnState2, v4, v5, v6 = monetizationClientTool.findRequestInTurnState(
					p,
					TOOL_NAME,
					clone
				)
				if requestInTurnState2 == nil then
					return nil, nil, nil, nil
				end
				return requestInTurnState2, withLegacyKind(v4), v5, v6 -- inferred equivalent call
			elseif ownsRequest(v) then -- inferred equivalent call
				return requestInTurnState, v, v2, v3
			end
			clone[requestInTurnState] = true
		end
	end

	local function parseInput(p)
		local kind2 = resolveKind(p) -- inferred equivalent call
		if kind2 == nil then
			return nil, describeKindError(p)
		elseif kind2 ~= kind then
			return nil, ("kind=%s is not available in this session."):format(kind2), "kind_unavailable"
		end
		local crossKindError = findCrossKindError(p, kind)
		if crossKindError ~= nil then
			return nil, crossKindError
		end
		local clone = table.clone(p)
		clone.kind = nil
		return byKind3[kind](clone)
	end

	local function formatResultContent(p)
		if typeof(p) == "table" and p.kind == nil then
			p = table.clone(p)
			p.kind = kind
		end
		return monetizationClientTool.formatResultContent(p)
	end

	return {
		TOOL_NAME = "manage_monetization",
		KIND = kind,
		findRequestInTurnState = findRequestInTurnState,
		parseInput = parseInput,
		getActionKind = monetizationClientTool.getActionKind,
		formatResultContent = formatResultContent,
		formatRejectionContent = function(p: string, p2: string?)
			return monetizationClientTool.formatRejectionContent(p, p2, kind)
		end,
		findManageDevProductRequestInTurnState = findRequestInTurnState,
		parseManageDevProductInput = parseInput,
		resolveRequestKind = resolveKind,
	}
end

return {
	TOOL_NAME = "manage_monetization",
	KINDS = kinds,
	resolveKind = resolveKind,
	createLocalToolDefinition = createLocalToolDefinition,
	forKind = forKind,
}