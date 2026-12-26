local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local Signals = require(parent.Signals)
local Constants = require(AvatarExperienceCommon.Constants)
local SafeAppStorageService = require(AvatarExperienceCommon.Lib.SafeAppStorageService)

local defineFastString = game:DefineFastString("AXTooltipAllowedTooltips", "")

local defineFastFlag = game:DefineFastFlag("AXTooltipUseMemStorage", false)

local item = game:DefineFastInt("AXTooltipMaxNumberOfTimesSeen", 2)

local function deserializeSeenTooltips(text: string)
	local result = {}
	local parts = text:split(",")
	for _, part in parts do
		result[part] = if result[part] then result[part] + 1 else 1
	end

	return result
end

local function serializeSeenTooltips(items): string
	local keys = {}
	for key, item2 in items do
		local minItem = math.min(item, item2)
		for _ = 1, minItem do
			table.insert(keys, key)
		end
	end

	return table.concat(keys, ",")
end

local function createAXTooltipStore()
	local parts = defineFastString:split(",")

	local item2 = SafeAppStorageService.getItem(Constants.AX_TOOLTIP_STORAGE_KEY, defineFastFlag)
	local deserializedSeenTooltips = deserializeSeenTooltips(item2)

	local partSet = {}
	local deserializedSeenTooltipsByPart = {}

	for _, part in parts do
		local deserializedSeenTooltip = deserializedSeenTooltips[part] or 0
		if deserializedSeenTooltip < item then
			partSet[part] = true
		end

		deserializedSeenTooltipsByPart[part] = deserializedSeenTooltip
	end

	SafeAppStorageService.setItem(
		Constants.AX_TOOLTIP_STORAGE_KEY,
		serializeSeenTooltips(deserializedSeenTooltipsByPart),
		defineFastFlag
	)
	SafeAppStorageService.flush()

	local signal, fn = Signals.createSignal(partSet)
	local signal2, fn2 = Signals.createSignal(deserializedSeenTooltipsByPart)

	local dict = {}

	local function getIsTooltipAllowedToBeShownSignal(key: string)
		if dict[key] == nil then
			dict[key] = Signals.createComputed(function(p): boolean
				local result = signal(p)
				return result[key] == true
			end)
		end
		return dict[key]
	end

	local function dismissTooltip(key: string, flag: boolean?)
		local clone = table.clone(signal(false))

		if clone[key] ~= true then
			return
		end

		clone[key] = false
		fn(clone)

		local items = signal2(false)

		local item3 = items[key] or 0
		if not flag or item3 >= item then
			items[key] = item
		else
			items[key] = item3 + 1
		end

		SafeAppStorageService.setItem(
			Constants.AX_TOOLTIP_STORAGE_KEY,
			serializeSeenTooltips(items),
			defineFastFlag
		)
		SafeAppStorageService.flush()

		fn2(items)
	end

	return {
		getIsTooltipAllowedToBeShown = getIsTooltipAllowedToBeShownSignal,
		dismissTooltip = dismissTooltip,
	}
end

return createAXTooltipStore