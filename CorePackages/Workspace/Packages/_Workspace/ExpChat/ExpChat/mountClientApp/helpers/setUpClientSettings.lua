local UserGameSettings = UserSettings():GetService("UserGameSettings")

local ExpChat = script:FindFirstAncestor("ExpChat")

local Actions = ExpChat.Actions
local ClientSettingsLoaded = require(Actions.ClientSettingsLoaded)
local ClientSettingsChanged = require(Actions.ClientSettingsChanged)

return function(object)
	object:dispatch(ClientSettingsLoaded({
		preferredTransparency = UserGameSettings.PreferredTransparency,
	}))

	UserGameSettings:GetPropertyChangedSignal("PreferredTransparency"):Connect(function()
		object:dispatch(ClientSettingsChanged("preferredTransparency", UserGameSettings.PreferredTransparency))
	end)
end