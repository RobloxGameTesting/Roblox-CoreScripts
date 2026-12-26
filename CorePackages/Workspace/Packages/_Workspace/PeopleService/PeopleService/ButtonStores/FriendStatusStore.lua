local Players = game:GetService("Players")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local PeopleUtility = require(parent.PeopleUtility)
local Foundation = require(parent2.Foundation)

local ButtonVariant = Foundation.Enums.ButtonVariant

local PeopleBlockStatusStore = require(script.Parent.PeopleBlockStatusStore)

local function createFriendStatusStore()
	local localPlayer = Players.LocalPlayer

	local byUserId = {}

	local friendStatusChangedConnection

	local function getCurrentFriendStatus(userId: number) -- 1 equivalent call inferred from this helper
		if not userId or not localPlayer then
			return Enum.FriendStatus.Unknown
		end

		local success, result = pcall(function()
			local player = Players:GetPlayerByUserId(userId)
			if player then
				return localPlayer:GetFriendStatus(player)
			end
			return Enum.FriendStatus.Unknown
		end)

		return success and result or Enum.FriendStatus.Unknown
	end

	local function getFriendStatusSignal(userId: number)
		if not userId then
			return Signals.createSignal(Enum.FriendStatus.Unknown)
		end

		if byUserId[userId] then
			return byUserId[userId].getter
		end
		local currentFriendStatus = getCurrentFriendStatus(userId) -- inferred equivalent call
		local signal, setter = Signals.createSignal(currentFriendStatus)

		byUserId[userId] = {
			getter = signal,
			setter = setter,
		}

		return signal
	end

	local function onFriendStatusChanged(player, p)
		if byUserId[player.UserId] then
			byUserId[player.UserId].setter(p)
		end
	end

	local function getShouldShowFriendButton(p: number?, p2)
		return Signals.createComputed(function(p3): boolean
			local result = PeopleUtility.showPersonButtons(p2, p)
			if not result or not p then
				return false
			end

			local playerBlockStatus = PeopleBlockStatusStore.getPlayerBlockStatus(p)
			local result2 = playerBlockStatus(p3)

			return not result2
		end)
	end

	local function getFriendButtonText(userId: number?, data)
		if not userId then
			return Signals.createSignal(data.addPerson)
		end

		return Signals.createComputed(function(p)
			local friendStatus = getFriendStatusSignal(userId)(p)

			if friendStatus == Enum.FriendStatus.Friend then
				return data.isFriend
			elseif friendStatus == Enum.FriendStatus.FriendRequestSent then
				return data.requestSent
			end

			return data.addPerson
		end)
	end

	local function getFriendButtonVariant(userId: number?)
		if not userId then
			return Signals.createSignal(ButtonVariant.Subtle)
		end

		return Signals.createComputed(function(p)
			local friendStatus = getFriendStatusSignal(userId)(p)

			if friendStatus == Enum.FriendStatus.Friend or friendStatus == Enum.FriendStatus.FriendRequestSent then
				return ButtonVariant.Text
			end
			return ButtonVariant.Subtle
		end)
	end

	local function getFriendStatus(userId: number?)
		if not userId then
			return Signals.createSignal(false)
		end

		return Signals.createComputed(function(p): boolean
			local friendStatus = getFriendStatusSignal(userId)(p)
			return friendStatus == Enum.FriendStatus.Friend
		end)
	end

	local function getIsFriendButtonDisabled(userId: number?)
		if not userId then
			return Signals.createSignal(false)
		end

		return Signals.createComputed(function(p): boolean
			local friendStatus = getFriendStatusSignal(userId)(p)
			return friendStatus == Enum.FriendStatus.Friend or friendStatus == Enum.FriendStatus.FriendRequestSent
		end)
	end

	local function getIsFriendButtonGrayedOut(userId: number?)
		if not userId then
			return Signals.createSignal(false)
		end

		return Signals.createComputed(function(p): boolean
			local friendStatus = getFriendStatusSignal(userId)(p)
			return friendStatus == Enum.FriendStatus.FriendRequestSent
		end)
	end

	local function sendFriendRequest(p)
		if not p or not localPlayer then
			return
		end

		localPlayer:RequestFriendship(p)
	end

	local function initializeFriendStatusListener() -- 1 equivalent call inferred from this helper
		if localPlayer then
			friendStatusChangedConnection = localPlayer.FriendStatusChanged:Connect(onFriendStatusChanged)
		end
	end

	local function cleanup()
		if friendStatusChangedConnection then
			friendStatusChangedConnection:Disconnect()
			friendStatusChangedConnection = nil
		end

		byUserId = {}
	end

	initializeFriendStatusListener() -- inferred equivalent call

	return {
		getShouldShowFriendButton = getShouldShowFriendButton,
		getFriendButtonText = getFriendButtonText,
		getFriendButtonVariant = getFriendButtonVariant,
		getFriendStatus = getFriendStatus,
		getIsFriendButtonDisabled = getIsFriendButtonDisabled,
		getIsFriendButtonGrayedOut = getIsFriendButtonGrayedOut,
		sendFriendRequest = sendFriendRequest,
		cleanup = cleanup,
	}
end

return createFriendStatusStore()