local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local Settings = Modules:WaitForChild("Settings")
local MenuButtons = Settings:WaitForChild("Components"):WaitForChild("MenuButtons")

local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local useSignalState = SignalsReact.useSignalState

local MenuButtons2 = require(MenuButtons:WaitForChild("MenuButtons"))

return function()
	local SettingsHubService = React.useMemo(function()
		return PeopleService.getService("SettingsHubService")
	end, {})

	local signalState = useSignalState(SettingsHubService.showMenuButtonsContainer)

	local experienceControlStore = React.useMemo(function()
		local hubRef = SettingsHubService.hubRef()
		if hubRef then
			return hubRef:GetExperienceControlStore()
		end
		return nil
	end, {})

	if not experienceControlStore or not signalState then
		return nil
	end

	return React.createElement(
		View,
		{ LayoutOrder = -1, tag = "size-full-1000" },
		{
			MenuButtonsContainer = React.createElement(MenuButtons2, {
				onLeaveGame = experienceControlStore.onLeaveGame,
				onRespawn = experienceControlStore.onRespawn,
				onResume = experienceControlStore.onResume,
				setAddMenuKeyBindings = function() end,
				setRemoveMenuKeyBindings = function() end,
				getVisibility = function(): boolean
					return true
				end,
				getCanRespawn = experienceControlStore.getCanRespawn,
			}),
		}
	)
end