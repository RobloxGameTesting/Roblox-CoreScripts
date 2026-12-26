local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ExpressionTrayView = require(ChatUIPrimitives.Components.ExpressionTray.ExpressionTrayView)
local useExpressionTrayController = require(ChatUIPrimitives.Hooks.useExpressionTrayController)
local useInExperienceLocalization = require(ChatUIPrimitives.Hooks.useInExperienceLocalization)
local useLayoutMode = require(ChatUIPrimitives.Hooks.useLayoutMode)
local withPresetDisclaimer = require(ChatUIPrimitives.PresetChat.withPresetDisclaimer)
local getExpressionCooldownStore = require(ChatUIPrimitives.getExpressionCooldownStore).getExpressionCooldownStore
local getDefaultCooldownKey = require(ChatUIPrimitives.getDefaultCooldownKey)
local expressionCatalogStore = require(ChatUIPrimitives.expressionCatalogStore)
local createExpressionCatalogResource = require(ChatUIPrimitives.createExpressionCatalogResource)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)
local FFlagExpChatPresetGroupFooter = require(ChatUIPrimitives.Flags.FFlagExpChatPresetGroupFooter)

local FFlagExpChatExpressionTrayRecoverFromSendError = require(ChatUIPrimitives.Flags.FFlagExpChatExpressionTrayRecoverFromSendError)

local v = game:DefineFastInt("PresetChatCooldownLuaMs", 10000) / 1000

local signal = Signals.createSignal("disabled")
local signal2 = Signals.createSignal({})
local signal3 = Signals.createSignal(nil)
local v2 = {}

local function useExpressionTray(data)
	local layoutMode = useLayoutMode()

	local catalogResource = if data then data.catalogResource else nil
	local expressionCatalogStore2 = if data ~= nil and catalogResource == nil then expressionCatalogStore else nil

	local signalState = SignalsReact.useSignalState(if expressionCatalogStore2 ~= nil then expressionCatalogStore2.getStatus else signal)

	local signalState2 = SignalsReact.useSignalState(if expressionCatalogStore2 ~= nil then expressionCatalogStore2.getCategoryGroups else signal2)

	local signalState3 = SignalsReact.useSignalState(if catalogResource ~= nil then catalogResource.getCatalog else signal3)
	local v3, categoryGroups

	if catalogResource ~= nil then
		v3 = if signalState3 ~= nil then signalState3.status else "disabled"

		local categoryGroups2 = if signalState3 ~= nil then signalState3.categoryGroups else nil
		categoryGroups = if categoryGroups2 ~= nil then categoryGroups2 else v2
	else
		v3 = signalState
		categoryGroups = signalState2
	end
	if FFlagExpChatPresetGroupFooter then
		local inExperienceLocalization = useInExperienceLocalization()

		categoryGroups = React.useMemo(function()
			return withPresetDisclaimer(categoryGroups, inExperienceLocalization)
		end, { categoryGroups, inExperienceLocalization })
	end
	local expressionCooldownStore = getExpressionCooldownStore(if data then data.cooldownScope else nil)
	local cooldownEndsAtByKey = SignalsReact.useSignalState(expressionCooldownStore.getCooldownEndsAtByKey)

	local expressionTrayController = useExpressionTrayController({ categoryGroups = categoryGroups })
	local close = expressionTrayController.close
	local ref = React.useRef(false)

	local canSend = if data then data.canSend else false

	React.useEffect(function()
		local catalogResource2 = catalogResource
		if catalogResource2 ~= nil then
			if not canSend then
				close()
				return
			end
			catalogResource2.acquire()
			return function()
				catalogResource2.release()
			end
		end

		if not canSend or expressionCatalogStore2 == nil then
			close()
			return
		end
		expressionCatalogStore2.acquire()
		return function()
			expressionCatalogStore2.release()
		end
	end, { canSend, catalogResource, expressionCatalogStore2, close })

	local onKeyboardActivated = if data then data.onKeyboardActivated else nil
	local onKeyboardActivated2 = React.useCallback(function()
		close()
		if onKeyboardActivated then
			onKeyboardActivated()
		end
	end, { close, onKeyboardActivated })

	local sendExpression = if data then data.sendExpression else nil
	local cooldownDurationSeconds =
		if data and data.cooldownDurationSeconds ~= nil then data.cooldownDurationSeconds else v

	local onExpressionActivated = React.useCallback(function(p)
		if sendExpression == nil then
			return
		end
		local defaultCooldownKey = getDefaultCooldownKey(p)

		if defaultCooldownKey ~= nil then
			local cooldownEndsAt = expressionCooldownStore.getCooldownEndsAt(defaultCooldownKey)
			if cooldownEndsAt ~= nil and os.clock() < cooldownEndsAt then
				return
			end
		end
		if ref.current then
			return
		end

		ref.current = true
		if defaultCooldownKey ~= nil then
			expressionCooldownStore.startCooldown(defaultCooldownKey, os.clock() + cooldownDurationSeconds)
		end
		close()
		task.spawn(function()
			if FFlagExpChatExpressionTrayRecoverFromSendError then
				local success, result = pcall(sendExpression, p)
				ref.current = false

				if success and not result and defaultCooldownKey ~= nil then
					expressionCooldownStore.clearCooldown(defaultCooldownKey)
				end
				if not success then
					error(result, 0)
				end
			else
				local result = sendExpression(p)
				ref.current = false

				if not result and defaultCooldownKey ~= nil then
					expressionCooldownStore.clearCooldown(defaultCooldownKey)
				end
			end
		end)
	end, { sendExpression, cooldownDurationSeconds, close, expressionCooldownStore })

	local onOpenChanged = if data then data.onOpenChanged else nil
	local isVisible = canSend and v3 == "enabled" and #categoryGroups > 0
	local v4 = expressionTrayController.isOpen and isVisible
	React.useEffect(function()
		if onOpenChanged then
			onOpenChanged(v4)
		end
	end, { v4, onOpenChanged })

	if data == nil then
		return nil
	end

	return {
		isVisible = isVisible,
		isOpen = expressionTrayController.isOpen,
		layoutMode = layoutMode,
		focusNavEnabled = data.focusNavEnabled,
		canLocalUserChat = data.canLocalUserChat,
		footerText = data.footerText,
		categoryGroups = categoryGroups,
		activeGroupId = expressionTrayController.activeGroupId,
		cooldownDurationSeconds = cooldownDurationSeconds,
		cooldownEndsAtByKey = cooldownEndsAtByKey,
		onEntryActivated = expressionTrayController.onEntryActivated,
		onPressedOutside = close,
		onGroupActivated = expressionTrayController.onGroupActivated,
		onExpressionActivated = onExpressionActivated,
		onKeyboardActivated = onKeyboardActivated2,
	}
end

return useExpressionTray