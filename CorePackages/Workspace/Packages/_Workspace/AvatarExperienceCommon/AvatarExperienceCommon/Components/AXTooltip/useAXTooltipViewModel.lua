local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useIsSpatial = require(parent.Responsive).useIsSpatial
local useEarlyIsFocused = require(parent.Navigation).useEarlyIsFocused
local SignalsReact = require(parent.SignalsReact)
local AXTooltipStore = require(AvatarExperienceCommon.Stores.AXTooltipStore)

local duration = game:DefineFastInt("AXTooltipTimeToDismiss", 5)
local FFlagAXTooltipAlignAndMaxWidth = require(parent.AvatarExperienceFlags).FFlagAXTooltipAlignAndMaxWidth

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local function useAXTooltipViewModel(data)
	local aXTooltipStore = AXTooltipStore(false)
	local tokens = if FFlagAXTooltipAlignAndMaxWidth then Foundation.Hooks.useTokens() else nil

	local localization = useLocalization({ tooltipText = data.tooltipLocalizationKey })
	local localizedText = data.localizedText or localization.tooltipText

	local isSpatial = useIsSpatial()
	local earlyIsFocused = useEarlyIsFocused()

	local signalState = SignalsReact.useSignalState(aXTooltipStore.getIsTooltipAllowedToBeShown(data.tooltipStorageKey))

	local isOpen = data.showTooltip and signalState and earlyIsFocused and not isSpatial

	local callback = React.useCallback(function()
		aXTooltipStore.dismissTooltip(data.tooltipStorageKey)
	end, { data.tooltipStorageKey })

	if data.dismissTooltipRef and data.showTooltip then
		data.dismissTooltipRef.current = callback
	end

	React.useEffect(function()
		if isOpen then
			task.spawn(function()
				task.wait(duration)
				aXTooltipStore.dismissTooltip(data.tooltipStorageKey, true)
			end)
		end
	end, { isOpen })

	local product
	if FFlagAXTooltipAlignAndMaxWidth and tokens and data.maxWidth then
		product = data.maxWidth * tokens.Config.UI.Scale
	end

	return {
		isOpen = isOpen,
		popoverSide = data.popoverSide,
		tooltipText = localizedText,
		maxWidth = if FFlagAXTooltipAlignAndMaxWidth then product else nil,
		align = if FFlagAXTooltipAlignAndMaxWidth then data.align else nil,
		onTooltipActivated = callback,
	}
end

return useAXTooltipViewModel