local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useNavigation = require(parent.Navigation).useNavigation

local AvatarItemGiftReviewSheetPlaceholderView = require(script.Parent.AvatarItemGiftReviewSheetPlaceholderView)
local buildGiftItem = require(AvatarExperienceGifting.Utils.buildGiftItem)
local GiftSendFlowNavigationOverrides = require(AvatarExperienceGifting.Types.GiftSendFlowNavigationOverrides)

local closeGiftSendFlow = AvatarExperienceNavigation.Utils.closeGiftSendFlow
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local function useAvatarItemGiftReviewSheetViewModel(p)
	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()

	local param = navigation.getParam("collectibleItemId")
	local param2 = navigation.getParam("recipientId")

	local giftItem = React.useMemo(function()
		return buildGiftItem(param)
	end, { param })

	local goBack = if p then p.goBack else nil
	local onBack = React.useCallback(function()
		if goBack then
			goBack()
		else
			navigation.pop()
		end
	end, { navigation, goBack })

	local closeSendFlow = if p then p.closeSendFlow else nil
	local onClose = React.useCallback(function()
		if closeSendFlow then
			closeSendFlow()
		else
			closeGiftSendFlow(navigation)
		end
	end, { navigation, closeSendFlow })

	local v = avatarRoute.isVisible and avatarRoute.current.key == navigation.state.key

	return {
		isVisible = giftItem ~= nil and param2 ~= nil and v,
		onBack = onBack,
		onClose = onClose,
	}
end

return useAvatarItemGiftReviewSheetViewModel