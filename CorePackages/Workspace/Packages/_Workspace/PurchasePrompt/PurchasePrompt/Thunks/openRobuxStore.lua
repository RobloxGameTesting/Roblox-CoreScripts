local Package = script.Parent.Parent

local SetPromptState = require(Package.Actions.SetPromptState)
local PromptState = require(Package.Enums.PromptState)
local PlatformInterface = require(Package.Services.PlatformInterface)
local Thunk = require(Package.Thunk)

local list = { PlatformInterface }

local function openRobuxStore()
	return Thunk.new(script.Name, list, function(object, platformInterfaces)
		local platformInterface = platformInterfaces[PlatformInterface]

		object:dispatch(SetPromptState(PromptState.UpsellInProgress))
		platformInterface.openRobuxStore()
	end)
end

return openRobuxStore