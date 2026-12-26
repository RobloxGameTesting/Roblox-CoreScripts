local AvatarEditorService = game:GetService("AvatarEditorService")

local Package = script.Parent.Parent
local OpenPrompt = require(Package.Actions.OpenPrompt)

local GetOutfitName = require(Package.Network.GetOutfitName)

local PromptType = require(Package.PromptType)

return function(outfitId)
	return function(object)
		GetOutfitName(outfitId):andThen(function(outfitName)
			object:dispatch(OpenPrompt(PromptType.RenameOutfit, {
				outfitId = outfitId,
				outfitName = outfitName,
			}))
		end, function(_)
			AvatarEditorService:SignalRenameOutfitFailed()
		end)
	end
end