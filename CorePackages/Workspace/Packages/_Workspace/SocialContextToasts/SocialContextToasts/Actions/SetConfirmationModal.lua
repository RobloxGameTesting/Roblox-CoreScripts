local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(isConfirmationModalOpen, closeCallback)
	return {
		isConfirmationModalOpen = isConfirmationModalOpen,
		closeCallback = closeCallback,
	}
end)