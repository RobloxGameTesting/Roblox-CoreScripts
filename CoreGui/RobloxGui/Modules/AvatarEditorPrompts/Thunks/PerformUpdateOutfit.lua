local AvatarEditorService = game:GetService("AvatarEditorService")

local Package = script.Parent.Parent
local CloseOpenPrompt = require(Package.Actions.CloseOpenPrompt)

local GetConformedHumanoidDescription = require(Package.GetConformedHumanoidDescription)

return function(object)
	local humanoidDescription = object:getState().promptInfo.humanoidDescription

	GetConformedHumanoidDescription(humanoidDescription, false):andThen(function(p)
		AvatarEditorService:PerformUpdateOutfit(p)
	end, function(_)
		AvatarEditorService:SignalUpdateOutfitFailed()
	end)

	object:dispatch(CloseOpenPrompt())
end