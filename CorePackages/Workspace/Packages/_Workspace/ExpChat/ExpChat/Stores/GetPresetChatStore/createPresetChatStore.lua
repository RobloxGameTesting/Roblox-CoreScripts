local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, setIsEnabled = createSignal(false)
	local signal2, setIsLoading = createSignal(true)
	local signal3, setIsTrayOpen = createSignal(false)
	local signal4, setCategoryGroups = createSignal({})
	local signal5, setSelectedGroupIndex = createSignal(1)
	local signal6, setVersion = createSignal("")
	local signal7, setAccessLevel = createSignal("Disabled")
	local signal8, setLayoutModeOverride = createSignal(nil)
	local signal9, setPresetCooldownEndsAt = createSignal(nil)
	local signal10, setChatWindowBottomY = createSignal(0)
	local signal11, setPresetClickCounts = createSignal({})
	local signal12, setViewedGroupIds = createSignal({})

	local function incrementPresetClickCount(key: string)
		local clone = table.clone(signal11(false))
		clone[key] = if clone[key] then clone[key] + 1 else 1
		setPresetClickCounts(clone)
	end

	local function markGroupViewed(key: string)
		if signal12(false)[key] then
			return
		end
		local clone = table.clone(signal12(false))
		clone[key] = true
		setViewedGroupIds(clone)
	end

	return {
		getIsEnabled = signal,
		getIsLoading = signal2,
		getIsTrayOpen = signal3,
		getCategoryGroups = signal4,
		getSelectedGroupIndex = signal5,
		getVersion = signal6,
		getAccessLevel = signal7,
		getLayoutModeOverride = signal8,
		getPresetCooldownEndsAt = signal9,
		getChatWindowBottomY = signal10,
		getPresetClickCounts = signal11,
		getViewedGroupIds = signal12,
		setIsEnabled = setIsEnabled,
		setIsLoading = setIsLoading,
		setIsTrayOpen = setIsTrayOpen,
		setCategoryGroups = setCategoryGroups,
		setSelectedGroupIndex = setSelectedGroupIndex,
		setVersion = setVersion,
		setAccessLevel = setAccessLevel,
		setLayoutModeOverride = setLayoutModeOverride,
		setPresetCooldownEndsAt = setPresetCooldownEndsAt,
		setChatWindowBottomY = setChatWindowBottomY,
		setPresetClickCounts = setPresetClickCounts,
		incrementPresetClickCount = incrementPresetClickCount,
		setViewedGroupIds = setViewedGroupIds,
		markGroupViewed = markGroupViewed,
	}
end