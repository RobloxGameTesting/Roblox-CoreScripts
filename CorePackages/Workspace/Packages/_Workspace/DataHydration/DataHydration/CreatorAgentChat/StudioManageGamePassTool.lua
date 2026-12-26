local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local types = require(script.Parent.types)
local monetizationClientTool = require(script.Parent.monetizationClientTool)
local FFlagCreatorAgentChatMonetizationOneConsent = require(script.Parent.FFlagCreatorAgentChatMonetizationOneConsent)

local FFlagBuildExperienceGamePassRemoveFromInventory = require(parent.SharedFlags).FFlagBuildExperienceGamePassRemoveFromInventory

local enum = { "create", "list", "update", "activate", "deactivate" }

local enum2 = if FFlagBuildExperienceGamePassRemoveFromInventory
	then { "create", "list", "update", "activate", "deactivate", "removeFromInventory" }
	else enum

local MAXIMUM_SAFE_INTEGER = monetizationClientTool.MAXIMUM_SAFE_INTEGER

local function parseInput(data, flag: boolean?)
	local action, v = monetizationClientTool.parseAction(data, if flag then enum2 else enum)
	if action == nil then
		return nil, v
	end
	local result = monetizationClientTool.checkStringFields(data, { "name", "description" })
	if result ~= nil then
		return nil, result
	end

	local priceInRobux, v2 = monetizationClientTool.parsePrice(data.priceInRobux, 1, 999999999)
	if v2 ~= nil then
		return nil, v2
	end
	local state = {
		action = action,
		name = data.name,
		description = data.description,
		priceInRobux = priceInRobux,
		gamePassId = monetizationClientTool.parsePositiveSafeInteger(data.gamePassId),
	}
	if data.gamePassId ~= nil and state.gamePassId == nil then
		return nil, ("gamePassId must be a positive integer no greater than %.0f."):format(MAXIMUM_SAFE_INTEGER)
	end
	if flag then
		state.imageAssetId = monetizationClientTool.parsePositiveSafeInteger(data.imageAssetId)
		if data.imageAssetId ~= nil and state.imageAssetId == nil then
			return nil, ("imageAssetId must be a positive integer no greater than %.0f."):format(MAXIMUM_SAFE_INTEGER)
		end
	end
	if data.createAndGoLive ~= nil and not FFlagCreatorAgentChatMonetizationOneConsent then
		return nil, "createAndGoLive is unavailable."
	end

	local createAndGoLive, v3 = monetizationClientTool.parseCreateAndGoLive(data.createAndGoLive, action)
	if v3 ~= nil then
		return nil, v3
	end
	state.createAndGoLive = createAndGoLive
	if (action == "create" or action == "list") and data.gamePassId ~= nil then
		local v4
		if FFlagBuildExperienceGamePassRemoveFromInventory and flag then
			return v4, "gamePassId is only used to update, activate, deactivate or removeFromInventory a game pass."
		end
		return v4, "gamePassId is only used to update, activate or deactivate a game pass."
	end
	if
		action ~= "create"
		and action ~= "update"
		and (data.name ~= nil or data.description ~= nil or data.priceInRobux ~= nil or state.imageAssetId ~= nil)
	then
		local v4
		if flag then
			return v4, "Only create and update can set a game pass name, description, priceInRobux or imageAssetId."
		end
		return v4, "Only create and update can set a game pass name, description or priceInRobux."
	end

	if action == "create" then
		if state.name == nil or state.name == "" or state.priceInRobux == nil then
			return nil, "A name and priceInRobux are required to create a game pass."
		end
	elseif action ~= "list" and state.gamePassId == nil then
		return nil, "A gamePassId is required for this action."
	elseif
		action == "update"
		and state.name == nil
		and state.description == nil
		and state.priceInRobux == nil
		and state.imageAssetId == nil
	then
		local v4
		if flag then
			return v4, "An update needs a name, description, priceInRobux or imageAssetId."
		end
		return v4, "An update needs a name, description or priceInRobux."
	elseif action == "update" and state.name == "" then
		return nil, "A game pass name cannot be empty."
	end
	return state, nil
end

return {
	TOOL_NAME = "manage_game_pass",
	LOCAL_TOOL_DEFINITION = {
		name = "manage_game_pass",
		inputSchema = {
			type = "object",
			additionalProperties = false,
			required = { "action" },
			properties = {
				action = { type = "string", enum = enum },
				name = { type = "string" },
				description = { type = "string" },
				priceInRobux = {
					type = "integer",
					minimum = 1,
					maximum = 999999999,
				},
				gamePassId = { type = "integer", minimum = 1, maximum = MAXIMUM_SAFE_INTEGER },
				createAndGoLive = if FFlagCreatorAgentChatMonetizationOneConsent
					then {
						type = "boolean",
						description = "Only for create when the creator explicitly requests creation and sale in one approval. Creation stays off sale until a supported benefit is published and verified; custom or uncertain wiring stays off sale without another approval.",
					}
					else nil,
			},
		},
	},

	findRequestInTurnState = monetizationClientTool.createRequestFinder("manage_game_pass"),
	parseInput = parseInput,
	getActionKind = monetizationClientTool.getActionKind,
	formatResultContent = monetizationClientTool.formatResultContent,
	formatRejectionContent = monetizationClientTool.formatRejectionContent,
}