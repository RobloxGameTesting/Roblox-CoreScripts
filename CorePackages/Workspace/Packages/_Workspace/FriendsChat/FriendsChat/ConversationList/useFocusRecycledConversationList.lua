local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local RunService = game:GetService("RunService")

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Signals = require(parent.Signals)

local GetFriendsChatNavigationStore = require(FriendsChat.Stores.GetFriendsChatNavigationStore)
local isFocusRequestFresh = require(FriendsChat.Focus.isFocusRequestFresh)
local useClearFocusOnReusedRow = require(script.Parent.useClearFocusOnReusedRow)

local FocusNavigationContext = ReactFocusNavigation.FocusNavigationContext

local function useFocusRecycledConversationList(current: string?, callback)
	local focusNavigation = React.useContext(FocusNavigationContext)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(current)
	ref2.current = current
	local ref3 = React.useRef(nil)
	useClearFocusOnReusedRow(ref, ref3)

	local ref4 = React.useRef(nil)

	local callback2 = React.useCallback(function()
		local current = ref.current
		local refCurrent = ref2.current
		if current == nil or refCurrent == nil then
			return nil
		end
		return current.findRow(refCurrent)
	end, {})

	React.useEffect(function()
		local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
		local function getFocused() -- 2 equivalent calls inferred from this helper
			return if focusNavigation ~= nil then focusNavigation.focusedGuiObject:getValue() else nil
		end
		local heartbeatConnection
		local function stopWaiting() -- 3 equivalent calls inferred from this helper
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end
		local effect = Signals.createEffect(function(p)
			stopWaiting() -- inferred equivalent call
			local conversationListFocusRequestTime = friendsChatNavigationStore.getConversationListFocusRequestTime(p)
			if conversationListFocusRequestTime == nil then
				return
			end
			local current = ref4.current
			local focused

			if current ~= nil and current.requestTime == conversationListFocusRequestTime then
				focused = current.focused
			else
				focused = getFocused() -- inferred equivalent call

				ref4.current = { requestTime = conversationListFocusRequestTime, focused = focused }
			end

			local function tryConsume(): boolean
				local focused2 = getFocused() -- inferred equivalent call
				local v = isFocusRequestFresh(conversationListFocusRequestTime, os.clock(), 5)
					and (focused2 == nil or focused2 == focused)
				local v2 = if v then callback2() else nil
				if v and v2 == nil then
					return false
				end
				if v2 ~= nil then
					callback(v2)
				end
				friendsChatNavigationStore.clearConversationListFocusRequest()
				return true
			end
			if not tryConsume() then
				heartbeatConnection = RunService.Heartbeat:Connect(function()
					if tryConsume() then
						stopWaiting() -- inferred equivalent call
					end
				end)
			end
		end)
		return function()
			effect()
			stopWaiting() -- inferred equivalent call
		end
	end, { focusNavigation, callback2, callback })

	local callback3 = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return {}
		end
		local refCurrent = ref3.current
		local row = if refCurrent ~= nil then current.findRow(refCurrent) else nil
		local v = row or callback2()
		return if v ~= nil then { v } else {}
	end, { callback2 })

	return ref, callback3
end

return useFocusRecycledConversationList