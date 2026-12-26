local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)
local View = require(parent.Foundation).View
local SharedFlags = require(parent.SharedFlags)

local ItemDetailsView = require(script.Parent.ItemDetailsView)
local useItemDetailsViewModel = require(script.Parent.useItemDetailsViewModel)

local ShopAbuseReportOverlay = if SharedFlags.FFlagEnableReportingFlowForExperienceShop
	then require(InExperienceShop.Components.ShopAbuseReportOverlay)
	else nil

local function ItemDetailsContainer(p)
	local itemDetailsViewModel = useItemDetailsViewModel(p)
	local reportSession = itemDetailsViewModel.reportSession

	return React.createElement(
		View,
		{ tag = "size-full" },
		{
			Details = React.createElement(ItemDetailsView, itemDetailsViewModel),
			ReportOverlay = if reportSession and itemDetailsViewModel.onReportClose and ShopAbuseReportOverlay
				then React.createElement(ShopAbuseReportOverlay, {
					abuseVector = reportSession.abuseVector,
					targetId = reportSession.targetId,
					onClose = itemDetailsViewModel.onReportClose,
				})
				else nil,
		}
	)
end

return ItemDetailsContainer