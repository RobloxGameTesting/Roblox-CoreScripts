local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local Package = script.Parent.Parent
local SetCanChat = require(Package.Actions.SetCanChat)

local FFlagTopBarDeprecateChatRodux = require(Package.Flags.FFlagTopBarDeprecateChatRodux)

if FFlagTopBarDeprecateChatRodux then
	return nil
end

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ChatSelector = require(RobloxGui.Modules.ChatSelector)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

return function(object)
	coroutine.wrap(function()
		local v = true
		if not RunService:IsStudio() then
			local success, result = pcall(function()
				return Chat:CanUserChatAsync(localPlayer.UserId)
			end)
			v = success and result
		end

		object:dispatch(SetCanChat(v))
		if not v then
			ChatSelector:SetVisible(false)
		end
	end)()
end