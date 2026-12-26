local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local MessageFtuxTooltipVariant = require(script.Parent.MessageFtuxTooltipVariant)
local MessageFtuxTooltipDismissSignal = require(script.Parent.MessageFtuxTooltipDismissSignal)
local useMessageFtuxTooltipConfig = require(script.Parent.useMessageFtuxTooltipConfig)
local ChatConversationTelemetryEvents = require(AppChat.Components.ChatConversation.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)

local functions = {
	GetItem = function(self, storageKey)
		return AppStorageService:GetItem(storageKey)
	end,
	SetItem = function(self, storageKey, json)
		AppStorageService:SetItem(storageKey, json)
	end,
	Flush = function()
		AppStorageService:Flush()
	end,
}

local function useMessageFtuxTooltip(tooltipVariant, p)
	local v = p or functions
	local messageFtuxTooltipConfig = useMessageFtuxTooltipConfig(tooltipVariant)
	local current = useTelemetry(ChatConversationTelemetryLayer.Context)

	local ref = React.useRef(current)
	ref.current = current
	local localUserId = useLocalUserId() or ""
	local isDismissed, setIsDismissed = React.useState(true)
	local ref2 = React.useRef({})

	local callback = React.useCallback(function()
		ref.current.emit(ChatConversationTelemetryEvents.ConversationMessageFtuxTooltipImpression, {
			tooltipVariant = tooltipVariant,
		})
	end, { tooltipVariant })

	local callback2 = React.useCallback(function()
		ref.current.emit(ChatConversationTelemetryEvents.ConversationMessageFtuxTooltipDismissed, {
			tooltipVariant = tooltipVariant,
		})
	end, { tooltipVariant })

	local handleDismiss = React.useCallback(
		function()
			if isDismissed then
				return
			end
			callback2()
			ref2.current[localUserId] = messageFtuxTooltipConfig.textKey
			local success = pcall(function()
				v:SetItem(messageFtuxTooltipConfig.storageKey, HttpService:JSONEncode(ref2.current))
				v:Flush()
			end)
			setIsDismissed(success)
		end,
		{
			messageFtuxTooltipConfig.storageKey,
			messageFtuxTooltipConfig.textKey,
			localUserId,
			isDismissed,
			v,
			callback2,
		}
	)

	React.useEffect(
		function()
			local success, result = pcall(function()
				local item = v:GetItem(messageFtuxTooltipConfig.storageKey)
				return HttpService:JSONDecode(item)
			end)
			ref2.current = if success then result else {}
			local flag = ref2.current[localUserId] == messageFtuxTooltipConfig.textKey
			setIsDismissed(flag)
			if not flag then
				callback()
			end
		end,
		{
			messageFtuxTooltipConfig.storageKey,
			messageFtuxTooltipConfig.textKey,
			localUserId,
			v,
			callback,
		}
	)

	React.useEffect(function()
		if isDismissed then
			return
		end
		local dismissedConnection = MessageFtuxTooltipDismissSignal.dismissed:connect(function(p)
			if p == tooltipVariant then
				handleDismiss()
			end
		end)
		return function()
			dismissedConnection:disconnect()
		end
	end, { tooltipVariant, handleDismiss, isDismissed })

	local localization = useLocalization({ tooltipText = messageFtuxTooltipConfig.textKey })
	return React.useMemo(function()
		return {
			text = localization.tooltipText,
			isDismissed = isDismissed,
			handleDismiss = handleDismiss,
		}
	end, { localization.tooltipText, isDismissed, handleDismiss })
end

return useMessageFtuxTooltip