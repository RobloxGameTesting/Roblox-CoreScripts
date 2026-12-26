local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local useInspectAvatarData = require(ProfilePlatform.Components.InspectAvatar.useInspectAvatarData)

local useRecentActivityPurchase = require(script.Parent.useRecentActivityPurchase)

local function useRecentActivityInspectAndBuyViewModel(p)
	local assetIds = p.assetIds
	local result = React.useMemo(function()
		local result = {}
		for _, assetId in assetIds do
			table.insert(result, { assetId = assetId, itemType = Enums.ItemTypes.Asset })
		end
		return result
	end, { assetIds })

	local inspectAvatarData = useInspectAvatarData(result)
	local displayItems = inspectAvatarData.displayItems

	local recentActivityPurchase = useRecentActivityPurchase({
		displayItems = displayItems,
		localUserId = inspectAvatarData.localUserId,
		onClose = p.onClose,
	})

	local openItemDetails = React.useCallback(function(_: string, _: string, _: number?) end, {})

	return {
		displayItems = displayItems,
		selectedItems = recentActivityPurchase.selectedItems,
		isLoading = inspectAvatarData.isLoading,
		purchaseSummary = recentActivityPurchase.purchaseSummary,
		isPurchasing = recentActivityPurchase.isPurchasing,
		isConfirmingPurchase = recentActivityPurchase.isConfirmingPurchase,
		isShowingInsufficientRobux = recentActivityPurchase.isShowingInsufficientRobux,
		robuxBalance = recentActivityPurchase.robuxBalance,
		onToggleItem = recentActivityPurchase.onToggleItem,
		onBuyAll = recentActivityPurchase.onBuyAll,
		onConfirmPurchase = recentActivityPurchase.onConfirmPurchase,
		onCancelPurchase = recentActivityPurchase.onCancelPurchase,
		onDismissInsufficientRobux = recentActivityPurchase.onDismissInsufficientRobux,
		onClose = p.onClose,
		openItemDetails = openItemDetails,
	}
end

return useRecentActivityInspectAndBuyViewModel