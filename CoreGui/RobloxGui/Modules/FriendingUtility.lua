local HttpService = game:GetService("HttpService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local FFlagRemoveHardCodedFriendLimitPrompt = require(RobloxGui.Modules.Flags.FFlagRemoveHardCodedFriendLimitPrompt)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local FriendingUtility = {}
FriendingUtility.__index = FriendingUtility

local baseUrl = game:GetService("ContentProvider").BaseUrl:lower()
baseUrl = string.gsub(baseUrl, "http:", "https:")
local message = string.gsub(baseUrl, "www", "friends") .. "v1/users/{userId}/friends/count"

function FriendingUtility:GetFriendCountAsync(p)
	local count

	local success, result = pcall(function()
		local text = string.gsub(message, "{userId}", tostring(p))
		return HttpRbxApiService:GetAsyncFullUrl(text)
	end)
	if not success then
		print(message, "failed because", result)
		return nil
	end

	result = HttpService:JSONDecode(result)

	if result.count then
		count = result.count
	end

	return count
end

function FriendingUtility:MaxFriendCount(): number
	assert(
		not FFlagRemoveHardCodedFriendLimitPrompt,
		"Should not call MaxFriendCount when FFlagRemoveHardCodedFriendLimitPrompt is enabled"
	)
	return 200
end

local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")

localPlayer.FriendStatusChanged:connect(function(p, friendStatus)
	if friendStatus == Enum.FriendStatus.Friend then
		bindableEvent:Fire(p)
	elseif friendStatus == Enum.FriendStatus.NotFriend then
		bindableEvent2:Fire(p)
	end
end)

StarterGui:RegisterGetCore("PlayerFriendedEvent", function() return bindableEvent end)
StarterGui:RegisterGetCore("PlayerUnfriendedEvent", function() return bindableEvent2 end)

return FriendingUtility