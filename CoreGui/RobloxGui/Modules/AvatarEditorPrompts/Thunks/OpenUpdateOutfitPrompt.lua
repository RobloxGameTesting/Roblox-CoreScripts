local AvatarEditorService = game:GetService("AvatarEditorService")

local Package = script.Parent.Parent
local OpenPrompt = require(Package.Actions.OpenPrompt)

local GetOutfitName = require(Package.Network.GetOutfitName)

local PromptType = require(Package.PromptType)

return function(outfitId, humanoidDescription, rigType)
	return function(object)
		GetOutfitName(outfitId):andThen(function(outfitName)
			object:dispatch(OpenPrompt(PromptType.UpdateOutfit, {
				outfitId = outfitId,
				outfitName = outfitName,
				humanoidDescription = humanoidDescription,
				rigType = rigType,
			}))
		end, function(_)
			AvatarEditorService:SignalUpdateOutfitFailed()
		end)
	end
end