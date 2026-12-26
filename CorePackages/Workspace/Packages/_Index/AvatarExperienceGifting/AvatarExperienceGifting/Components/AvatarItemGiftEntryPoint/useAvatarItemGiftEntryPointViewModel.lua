local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Gifting = require(parent.Gifting)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useNavigation = require(parent.Navigation).useNavigation

local AvatarItemGiftEntryPointView = require(script.Parent.AvatarItemGiftEntryPointView)
local useAvatarItemGiftEligibility = require(AvatarExperienceGifting.Hooks.useAvatarItemGiftEligibility)

local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local function useAvatarItemGiftEntryPointViewModel(props)
	local collectibleItemId = props.collectibleItemId
	local isCircular = props.isCircular
	local layoutOrder = props.LayoutOrder

	local navigation = useNavigation()

	local avatarItemGiftEligibility = useAvatarItemGiftEligibility(collectibleItemId, props.eligibilityDeps)

	local areItemsGiftable = avatarItemGiftEligibility.areItemsGiftable

	local canGift = avatarItemGiftEligibility.canGift

	local onActivated = React.useCallback(function()
		if not canGift or collectibleItemId == nil or collectibleItemId == "" then
			return
		end

		navigation.navigate(AvatarScreen.SendGiftRecipientPicker, {
			collectibleItemId = collectibleItemId,
		})
	end, { canGift, collectibleItemId, navigation })

	local buttonProps = React.useMemo(function()
		return {
			onActivated = onActivated,
			isCircular = isCircular,
			LayoutOrder = layoutOrder,
		}
	end, { onActivated, isCircular, layoutOrder })

	return {
		isVisible = areItemsGiftable,
		buttonProps = buttonProps,
	}
end

return useAvatarItemGiftEntryPointViewModel