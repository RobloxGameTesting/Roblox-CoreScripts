local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Display = require(parent.Display)
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, setShouldShowGlobalChatTooltip = createSignal(false)
	local signal2, setIsChatWindowOpen = createSignal(false)
	local signal3, setIsGlobalChatTooltipDismissed = createSignal(false)
	local signal4, setIsGlobalChatTooltipEligible = createSignal(false)

	local computed = Signals.createComputed(function(p): boolean
		local displayStore = Display.GetDisplayStore(p)
		return displayStore.getViewportSize(p).X >= 720
	end)

	return {
		getShouldShowGlobalChatTooltip = signal,
		setShouldShowGlobalChatTooltip = setShouldShowGlobalChatTooltip,
		getIsChatWindowOpen = signal2,
		setIsChatWindowOpen = setIsChatWindowOpen,
		getIsGlobalChatTooltipDismissed = signal3,
		setIsGlobalChatTooltipDismissed = setIsGlobalChatTooltipDismissed,
		getIsGlobalChatTooltipEligible = signal4,
		setIsGlobalChatTooltipEligible = setIsGlobalChatTooltipEligible,
		getIsScreenWideEnough = computed,
		reportImpression = function() end,
	}
end