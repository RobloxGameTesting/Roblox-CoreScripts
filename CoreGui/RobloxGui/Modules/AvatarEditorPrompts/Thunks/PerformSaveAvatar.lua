local AvatarEditorService = game:GetService("AvatarEditorService")

local Package = script.Parent.Parent
local CloseOpenPrompt = require(Package.Actions.CloseOpenPrompt)

local GetConformedHumanoidDescription = require(Package.GetConformedHumanoidDescription)

return function(object)
	local addedAssets = object:getState().analyticsInfo.addedAssets or {}
	local removedAssets = object:getState().analyticsInfo.removedAssets or {}

	local humanoidDescription = object:getState().promptInfo.humanoidDescription

	GetConformedHumanoidDescription(humanoidDescription, false):andThen(
		function(p)
			AvatarEditorService:PerformSaveAvatarWithDescription(p, addedAssets, removedAssets)
		end,
		function(_)
			AvatarEditorService:SignalSaveAvatarFailed()
		end
	)
	object:dispatch(CloseOpenPrompt())
end