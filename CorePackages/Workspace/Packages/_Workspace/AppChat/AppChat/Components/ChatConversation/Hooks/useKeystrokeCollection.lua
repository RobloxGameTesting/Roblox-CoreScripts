local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Players = game:GetService("Players")
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local default = require(parent.LoggingProtocol).default

local KeystrokeEvent = require(AppChat.Analytics.KeystrokeEvent)

local getFIntAppChatBehaviorCollectionEnabledPercentage = require(AppChat.Flags.getFIntAppChatBehaviorCollectionEnabledPercentage)

local list = { Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter }

local function useKeystrokeCollection(p)
	local ref = React.useRef(false)
	local ref2 = React.useRef({})
	local ref3 = React.useRef({})
	local ref4 = React.useRef({})

	React.useEffect(function()
		local keystrokeCollectionEnabled = getAppFeaturePolicies().getKeystrokeCollectionEnabled()
		local fIntAppChatBehaviorCollectionEnabledPercentage = getFIntAppChatBehaviorCollectionEnabledPercentage()
		if
			fIntAppChatBehaviorCollectionEnabledPercentage > 0
			and Players.LocalPlayer
			and keystrokeCollectionEnabled
		then
			ref.current = fIntAppChatBehaviorCollectionEnabledPercentage > Players.LocalPlayer.UserId % 100
		end
	end, {})

	local callback = React.useCallback(function(chatContext: string)
		if #ref2.current >= 0 then
			p.eventLoggingFunc(default, KeystrokeEvent, {}, {
				chatContext = chatContext,
				keyPressedData = table.concat(ref2.current, ","),
				eventTypeData = table.concat(ref3.current, ","),
				timestampData = table.concat(ref4.current, ","),
			})
			ref2.current = {}
			ref3.current = {}
			ref4.current = {}
		end
	end, { p.eventLoggingFunc })

	local recordKeystroke = React.useCallback(function(flag: boolean, p2)
		if not ref.current then
			return
		end

		if flag then
			table.insert(ref2.current, p2.Name)
			table.insert(ref3.current, 0)
			table.insert(ref4.current, DateTime.now().UnixTimestampMillis)
		elseif Cryo.List.find(list, p2) == nil or #ref2.current ~= 0 then
			table.insert(ref2.current, p2.Name)
			table.insert(ref3.current, 1)
			table.insert(ref4.current, DateTime.now().UnixTimestampMillis)
		end

		if #ref2.current >= (p.maxKeystrokeDataLength or 200) then
			callback("UAMaxLengthReached")
		end
	end, { callback, p.maxKeystrokeDataLength })

	local recordTextChange = React.useCallback(function(text: string)
		if not ref.current then
			return
		end

		local text2 = string.sub(text, -1)
		table.insert(ref2.current, text2)
		table.insert(ref4.current, DateTime.now().UnixTimestampMillis)

		if #ref2.current >= (p.maxKeystrokeDataLength or 200) then
			callback("UAMaxLengthReached")
		end
	end, { callback, p.maxKeystrokeDataLength })

	local sendKeystrokeEventOnSend = React.useCallback(function()
		if ref.current then
			callback("UASendPressed")
		end
	end, { callback })

	return {
		recordKeystroke = recordKeystroke,
		recordTextChange = recordTextChange,
		sendKeystrokeEventOnSend = sendKeystrokeEventOnSend,
	}
end

return useKeystrokeCollection