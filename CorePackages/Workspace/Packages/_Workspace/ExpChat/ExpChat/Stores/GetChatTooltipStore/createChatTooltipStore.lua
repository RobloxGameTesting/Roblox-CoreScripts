local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Display = require(parent.Display)
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local createEffect = Signals.createEffect

local isUserChatEnabled = require(ExpChat.isUserChatEnabled)
local GetChatStatusStore = require(script.Parent.Parent.GetChatStatusStore)
local GetPresetChatStore = require(script.Parent.Parent.GetPresetChatStore)
local promptsApi = require(script.Parent.promptsApi)

local list = {
	"GlobalChatTooltip",
	"PresetChatTooltip",
}

local options = {
	isEligible = false,
	isDismissed = false,
	shouldShow = false,
}

return function()
	local signal, setIsChatWindowOpen = createSignal(false)
	local signal2, setIsChatInputBarVisible = createSignal(false)
	local signal3, setIsGlobalChatAvailable = createSignal(false)

	local computed = createComputed(function(p): boolean
		local displayStore = Display.GetDisplayStore(p)
		return displayStore.getViewportSize(p).X >= 720
	end)

	local chatStatusStore = GetChatStatusStore(false)
	local presetChatStore = GetPresetChatStore(false)

	local chatTooltips = {
		GlobalChatTooltip = function(p)
			return isUserChatEnabled(chatStatusStore.getChatStatus(p)) and signal3(p)
		end,
		PresetChatTooltip = function(p)
			return presetChatStore.getIsEnabled(p) and presetChatStore.getAccessLevel(p) == "Enabled"
		end,
	}

	local dict = {}

	local function ensureTooltip(key: string)
		local entry = dict[key]
		if entry then
			return entry
		end

		local signal, setEntry = createSignal(options)

		local v = {
			getEntry = signal,
			setEntry = setEntry,
			getIsEligible = createComputed(function(p)
				return signal(p).isEligible
			end),
			getIsDismissed = createComputed(function(p)
				return signal(p).isDismissed
			end),
			getShouldShow = createComputed(function(p)
				return signal(p).shouldShow
			end),
		}
		dict[key] = v
		return v
	end

	for _, item in list do
		ensureTooltip(item)
	end

	local function setField(p: string, key: string, value) -- 3 equivalent calls inferred from this helper
		local tooltip = ensureTooltip(p)
		tooltip.setEntry(function(dict)
			if dict[key] == value then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = value
			return clone
		end)
	end

	local function isTooltipValid(p, key: string) -- 2 equivalent calls inferred from this helper
		local chatTooltip = chatTooltips[key]
		if chatTooltip ~= nil and not chatTooltip(p) then
			return false
		end
		local entry = dict[key]
		if entry == nil then
			return false
		end
		local entry2 = entry.getEntry(p)
		return entry2.isEligible and not entry2.isDismissed
	end

	local signal4, fn = createSignal(nil)

	local effect = createEffect(function(p)
		local result = signal4(false)
		if result ~= nil and isTooltipValid(p, result) then -- inferred equivalent call
			return
		end

		for _, item in list do
			if isTooltipValid(p, item) then -- inferred equivalent call
				if result ~= item then
					fn(item)
				end
				return
			end
		end

		if result ~= nil then
			fn(nil)
		end
	end)

	return {
		getIsChatWindowOpen = signal,
		setIsChatWindowOpen = setIsChatWindowOpen,
		getIsChatInputBarVisible = signal2,
		setIsChatInputBarVisible = setIsChatInputBarVisible,
		getIsScreenWideEnough = computed,
		setIsGlobalChatAvailable = setIsGlobalChatAvailable,
		getActiveTooltipKey = signal4,
		getIsEligible = function(p: string)
			return ensureTooltip(p).getIsEligible
		end,
		setIsEligible = function(p: string, isEligible: boolean)
			setField(p, "isEligible", isEligible) -- inferred equivalent call
		end,
		getIsDismissed = function(p: string)
			return ensureTooltip(p).getIsDismissed
		end,
		setIsDismissed = function(p: string, isDismissed: boolean)
			setField(p, "isDismissed", isDismissed) -- inferred equivalent call
		end,
		getShouldShow = function(p: string)
			return ensureTooltip(p).getShouldShow
		end,
		setShouldShow = function(p: string, shouldShow: boolean)
			setField(p, "shouldShow", shouldShow) -- inferred equivalent call
		end,
		reportImpression = function(p: string)
			promptsApi.reportImpression(p)
		end,

		activeTooltipKeyEffect = effect,
	}
end