local AvatarEditorService = game:GetService("AvatarEditorService")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local Package = script.Parent.Parent
local OpenPrompt = require(Package.Actions.OpenPrompt)

local GetOutfitName = require(Package.Network.GetOutfitName)

local PromptType = require(Package.PromptType)

return function(outfitId)
	return function(object)
		GetOutfitName(outfitId):andThen(function(outfitName)
			object:dispatch(OpenPrompt(PromptType.DeleteOutfit, {
				outfitId = outfitId,
				outfitName = outfitName,
			}))
		end, function(_)
			AvatarEditorService:SignalDeleteOutfitFailed()
		end)
	end
end