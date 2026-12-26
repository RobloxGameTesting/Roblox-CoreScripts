local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local useRealtimeNamespace = require(parent.RealtimeDelivery).useRealtimeNamespace
local userModel = require(parent.UserLib).Models.UserModel

local GameInviteFriendRow = require(script.Parent.GameInviteFriendRow)
local FIntGameInviteOnlineFriendsRefetchThrottleSec = require(GameInvite.Flags.FIntGameInviteOnlineFriendsRefetchThrottleSec)

local function isOfflineReport(item): boolean -- 1 equivalent call inferred from this helper
	local presenceReport = item.PresenceReport
	return presenceReport ~= nil and presenceReport.userPresenceType == 0
end

local function hasListedFriendComeOnline(items, current): boolean
	for _, item in items do
		local entry = current[tostring(item.UserId)]
		if entry ~= nil and entry.presence == userModel.PresenceType.OFFLINE and not isOfflineReport(item) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function useRefetchOnlineFriendsOnPresenceEvent(current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(os.clock())
	local ref3 = React.useRef(nil)

	local callback = React.useCallback(function()
		ref3.current = nil
		ref2.current = os.clock()
		DataHydration.Friends.FriendsStore.get().RefetchOnlineFriends()
	end, {})

	useRealtimeNamespace("PresenceBulkNotifications", function(items)
		if type(items) ~= "table" or ref3.current ~= nil then
			return
		end
		if not hasListedFriendComeOnline(items, ref.current) then
			return
		end

		local duration = FIntGameInviteOnlineFriendsRefetchThrottleSec - (os.clock() - ref2.current)
		if duration <= 0 then
			callback()
		else
			ref3.current = task.delay(duration, callback)
		end
	end, {})

	React.useEffect(function()
		return function()
			local current = ref3.current
			if current ~= nil then
				task.cancel(current)
				ref3.current = nil
			end
		end
	end, {})
end

return useRefetchOnlineFriendsOnPresenceEvent