local AvatarEditorService = game:GetService("AvatarEditorService")

local Package = script.Parent.Parent
local CloseOpenPrompt = require(Package.Actions.CloseOpenPrompt)

local GetConformedHumanoidDescription = require(Package.GetConformedHumanoidDescription)

return function(p)
	return function(object)
		local humanoidDescription = object:getState().promptInfo.humanoidDescription

		GetConformedHumanoidDescription(humanoidDescription, false):andThen(function(p2)
			AvatarEditorService:PerformCreateOutfitWithDescription(p2, p)
		end, function(_)
			AvatarEditorService:SignalCreateOutfitFailed()
		end)

		object:dispatch(CloseOpenPrompt())
	end
end