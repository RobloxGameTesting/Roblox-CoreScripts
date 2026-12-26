local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local currentSignal
local currentSignal2

local function getOpenProfileRequested() -- 2 equivalent calls inferred from this helper
	local currentSignal3 = currentSignal
	if currentSignal3 ~= nil then
		return currentSignal3
	end

	local signal = Signal.new()
	currentSignal = signal
	return signal
end

local function getOpenAddFriendsRequested() -- 2 equivalent calls inferred from this helper
	local currentSignal = currentSignal2
	if currentSignal ~= nil then
		return currentSignal
	end

	local signal = Signal.new()
	currentSignal2 = signal
	return signal
end

local function requestOpenProfile(userId: string, extraProps)
	getOpenProfileRequested():fire({ -- inferred equivalent call
		userId = userId,
		extraProps = extraProps,
	})
end

local function subscribeOpenProfile(callback)
	return getOpenProfileRequested():connect(callback) -- inferred equivalent call
end

local function requestOpenAddFriends()
	getOpenAddFriendsRequested():fire() -- inferred equivalent call
end

local function subscribeOpenAddFriends(callback)
	return getOpenAddFriendsRequested():connect(callback) -- inferred equivalent call
end

return {
	requestOpenProfile = requestOpenProfile,
	subscribeOpenProfile = subscribeOpenProfile,
	requestOpenAddFriends = requestOpenAddFriends,
	subscribeOpenAddFriends = subscribeOpenAddFriends,
}