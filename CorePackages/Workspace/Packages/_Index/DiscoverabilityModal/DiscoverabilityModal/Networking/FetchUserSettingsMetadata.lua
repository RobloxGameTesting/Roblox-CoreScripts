local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local NetworkingUserSettings = dependencies.NetworkingUserSettings

return function()
	return function(object)
		object:dispatch(NetworkingUserSettings.GetUserSettingsMetadata.API())
	end
end