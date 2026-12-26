local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local GamePassConfig = require(parent.DataHydration.GamePassConfig)
local Promise = require(parent.Promise)

local FFlagBuildExperienceManageMonetizationTool = require(parent.SharedFlags).FFlagBuildExperienceManageMonetizationTool

local FFlagBuildExperienceGamePassRemoveFromInventory = require(parent.SharedFlags).FFlagBuildExperienceGamePassRemoveFromInventory

local chatTypes = require(script.Parent.chatTypes)
local localToolOverlay = require(script.Parent.localToolOverlay)
local createManageGamePassStore = require(script.Parent.createManageGamePassStore)
local createMonetizationToolController = require(script.Parent.createMonetizationToolController)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local manageGamePassStore

local function getStore() -- 6 equivalent calls inferred from this helper
	if manageGamePassStore == nil then
		manageGamePassStore = createManageGamePassStore()
	end
	return manageGamePassStore
end

local v = {
	tool = if FFlagBuildExperienceManageMonetizationTool
		then CreatorAgentChat.StudioManageMonetizationTool.forKind("gamePass")
		else CreatorAgentChat.StudioManageGamePassTool,
	itemKind = "gamePass",
	resultKey = "gamePass",
	list = function(p: number)
		return getStore().list(p):andThen(function(data) -- inferred equivalent call
			return {
				count = #data.gamePasses,
				gamePasses = data.gamePasses,
				nextPageToken = data.nextPageToken,
				truncated = data.isIncomplete == true,
			}
		end, function(data)
			if typeof(data) == "table" and data.code == GamePassConfig.INCOMPLETE_LIST_CODE then
				return {
					count = #data.gamePasses,
					gamePasses = data.gamePasses,
					nextPageToken = data.nextPageToken,
					truncated = true,
					truncatedReason = data.message,
				}
			end
			return Promise.reject(data)
		end)
	end,
	mutate = function(p: number, data)
		if data.action == "create" then
			return toolControllerUtils.withGeneratedImage(
				data.imageAssetId,
				"The pass image could not be loaded. No game pass was created.",
				function(imageFile)
					return getStore().create(p, { -- inferred equivalent call
						name = data.name,
						description = data.description,
						priceInRobux = data.priceInRobux,
						isForSale = false,
						imageFile = imageFile,
					})
				end
			)
		elseif data.action == "update" then
			return toolControllerUtils.withGeneratedImage(
				data.imageAssetId,
				"The pass image could not be loaded. No changes were made.",
				function(imageFile)
					return getStore().update(p, data.gamePassId, { -- inferred equivalent call
						name = data.name,
						description = data.description,
						priceInRobux = data.priceInRobux,
						imageFile = imageFile,
					})
				end
			)
		elseif data.action == "activate" then
			return getStore().activate(p, data.gamePassId) -- inferred equivalent call
		elseif data.action == "deactivate" then
			return getStore().deactivate(p, data.gamePassId) -- inferred equivalent call
		elseif FFlagBuildExperienceGamePassRemoveFromInventory and data.action == "removeFromInventory" then
			return getStore().removeFromInventory(p, data.gamePassId) -- inferred equivalent call
		end
		return Promise.reject({ errorMessage = ("Unsupported action '%s'."):format(tostring(data.action)) })
	end,
	itemIdOf = function(p): string?
		return if p.gamePassId ~= nil then tostring(p.gamePassId) else nil
	end,
	cardFields = function(p)
		return { imageAssetId = p.imageAssetId }
	end,
}

return function(p, p2, p3, p4)
	return createMonetizationToolController(v, p, p2, p3, p4)
end