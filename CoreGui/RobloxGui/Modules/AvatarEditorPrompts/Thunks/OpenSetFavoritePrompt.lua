local AvatarEditorService = game:GetService("AvatarEditorService")
local CorePackages = game:GetService("CorePackages")
local MarketplaceService = game:GetService("MarketplaceService")

local Promise = require(CorePackages.Packages.Promise)

local Package = script.Parent.Parent
local OpenPrompt = require(Package.Actions.OpenPrompt)

local PromptType = require(Package.PromptType)

return function(itemId, itemType, shouldFavorite)
	return function(object)
		return Promise.new(function(resolve, reject)
			local v = if itemType == Enum.AvatarItemType.Asset then Enum.InfoType.Asset else Enum.InfoType.Bundle

			local success, result = pcall(function()
				return MarketplaceService:GetProductInfoAsync(itemId, v)
			end)

			if success then
				object:dispatch(OpenPrompt(PromptType.SetFavorite, {
					itemId = itemId,
					itemName = result.Name,
					itemType = itemType,
					shouldFavorite = shouldFavorite,
				}))

				resolve()
			else
				AvatarEditorService:SignalSetFavoriteFailed()

				reject()
			end
		end)
	end
end