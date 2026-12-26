local AvatarEditorService = game:GetService("AvatarEditorService")

local parent = script.Parent.Parent
local CloseOpenPrompt = require(parent.Actions.CloseOpenPrompt)

return function(allowInventoryReadAccess)
	return function(object)
		AvatarEditorService:SetAllowInventoryReadAccess(allowInventoryReadAccess)

		object:dispatch(CloseOpenPrompt())
	end
end