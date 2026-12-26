local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Signals = require(parent.Signals)

local DeviceOrientationMode = require(parent.RobloxAppEnums).DeviceOrientationMode
local Constants = require(AvatarExperienceSlotBasedEditor.Constants)
local Categories = require(AvatarExperienceSlotBasedEditor.Enums.Categories)

local createSelectorSignal = require(parent.AXCommon).Utils.createSelectorSignal

local buildSlots = require(AvatarExperienceSlotBasedEditor.Utils.buildSlots)

local Types = require(AvatarExperienceSlotBasedEditor.Types)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSlotsDesktopRedesign = AvatarExperienceFlags.FFlagAXSlotsDesktopRedesign

local function createSlotBasedEditorStore(p)
	local selectorSignal = createSelectorSignal(p, function(p)
		return p.DeviceOrientation == DeviceOrientationMode.Portrait
	end)

	local v
	if FFlagAXSlotsDesktopRedesign then
		v = if selectorSignal(false) then Categories.Avatars else Categories.All
	elseif selectorSignal(false) then
		v = Categories.Avatars
	else
		v = Categories.Body
	end

	local signal, setSlotCategory = Signals.createSignal(v)
	local signal2, setSlotIndex = Signals.createSignal(1)

	local selectorSignal2 = createSelectorSignal(p, function(p)
		return p.AvatarExperience.AvatarEditor.Character.EquippedAssets or {}
	end)

	local computed = Signals.createComputed(function(p)
		return buildSlots(
			Constants.SlotEditorCategories[signal(p)].slots,
			selectorSignal2(p)
		)
	end)

	return {
		getSlotCategory = signal,
		setSlotCategory = setSlotCategory,
		getSlotIndex = signal2,
		setSlotIndex = setSlotIndex,
		getSlots = computed,
	}
end

return createSlotBasedEditorStore