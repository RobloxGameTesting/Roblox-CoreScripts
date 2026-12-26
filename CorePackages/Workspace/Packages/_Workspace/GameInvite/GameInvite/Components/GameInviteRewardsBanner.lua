local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local MarketplaceService = game:GetService("MarketplaceService")
local Foundation = require(parent.Foundation)
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local GameInviteRewardsInfoModal = require(GameInvite.Components.GameInviteRewardsInfoModal)
local GroupService = game:GetService("GroupService")
local Players = game:GetService("Players")

local function fn(userId: number)
	local v = ""
	if userId == nil or userId == 0 then
		return ""
	end
	if game.CreatorType == Enum.CreatorType.Group then
		local success, result = pcall(function()
			return GroupService:GetGroupInfoAsync(userId)
		end)
		if not success then
			v = ""
		end
		if result then
			v = result.Name
		end
	elseif game.CreatorType == Enum.CreatorType.User then
		local success
		success, v = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not success then
			v = ""
		end
	end
	return v
end

local function GameInviteRewardsBanner(p)
	local localization = useLocalization({
		rewardsModalTitle = "Roblox.ReferralRewards.RewardBannerModalTitle",
		rewardsHeader = {
			"Roblox.ReferralRewards.RewardBannerHeader",
			rewardName = p.rewardMetadata and p.rewardMetadata.name or "",
		},
		rewardsBody = {
			"Roblox.ReferralRewards.RewardBannerBody",
			gameName = if game.PlaceId ~= nil and game.PlaceId ~= 0
				then MarketplaceService:GetProductInfoAsync(game.PlaceId).Name
				else "",

			rewardName = p.rewardMetadata and p.rewardMetadata.name or "",
		},
		rewardsDetailsTitle = "Roblox.ReferralRewards.RewardBannerModalRewardDetails",
		rewardsLimitsTitle = "Roblox.ReferralRewards.AdditionalCreatorTerms",
		rewardsCreatorSupportText = {
			"Roblox.ReferralRewards.RewardBannerModalCreatorSupport",
			creatorName = game.CreatorId ~= nil and game.CreatorId ~= 0 and fn(game.CreatorId) or "",
		},
		rewardsExpiresText = "Roblox.ReferralRewards.Expires",
		rewardsTerms = "Roblox.ReferralRewards.ReferralProgramTerms",
	})

	local modalOpen, setModalOpen = React.useState(false)
	return React.createElement(React.Fragment, nil, {
		RewardInfoModal = modalOpen
			and p.rewardMetadata
			and localization
			and React.createElement(GameInviteRewardsInfoModal, {
				title = localization.rewardsModalTitle,
				rewardDetailsTitle = localization.rewardsDetailsTitle,
				rewardDetailsBody = p.rewardMetadata.description or "",
				rewardLimitsTitle = localization.rewardsLimitsTitle,
				rewardLimitsBody = p.rewardMetadata.limits or "",
				rewardCreatorSupportText = localization.rewardsCreatorSupportText,
				rewardsExpiresText = localization.rewardsExpiresText,
				rewardsTerms = localization.rewardsTerms,
				expiryUtc = p.rewardMetadata.rewardTimeOffset.endUtc or "",
				modalOpen = modalOpen,
				setModalOpen = setModalOpen,
			})
			or nil,
		RewardBannerContainer = React.createElement(Foundation.View, {
			tag = "row padding-x-xxlarge size-full-0 auto-y items-center",
			layoutOrder = p.layoutOrder,
		}, {
			RewardBannerCard = React.createElement(
				Foundation.View,
				{
					tag = "row size-full-0 auto-y wrap bg-surface-300 gap-medium padding-medium radius-medium align-y-top",
				},
				{
					RewardIcon = p.rewardMetadata
						and p.rewardMetadata.iconAssetId ~= nil
						and p.rewardMetadata.iconAssetId ~= ""
						and React.createElement(Foundation.Image, {
							Image = "rbxassetid://" .. p.rewardMetadata.iconAssetId,
							tag = "col shrink size-1200-1200 radius-medium self-end",
							LayoutOrder = 0,
						})
						or nil,

					RewardTextContainer = React.createElement(
						Foundation.View,
						{ tag = "col fill auto-xy items-start", LayoutOrder = 1 },
						{
							Text = React.createElement(Foundation.Text, {
								tag = "auto-xy text-title-medium text-wrap text-align-x-left",
								Text = localization.rewardsHeader,
								LayoutOrder = 0,
							}),
							Subtext = React.createElement(Foundation.Text, {
								tag = "auto-xy text-body-small text-wrap text-align-x-left",
								Text = localization.rewardsBody,
								LayoutOrder = 1,
							}),
						}
					),
					RewardInfoButtonView = React.createElement(
						Foundation.View,
						{ tag = "col auto-xy items-end", LayoutOrder = 2 },
						{
							RewardInfoButton = React.createElement(IconButton, {
								testId = "RewardInfoButton",
								icon = "icons/actions/info_small",
								size = IconSize.Small,
								onActivated = function()
									setModalOpen(true)
								end,
							}),
						}
					),
				}
			),
		}),
	})
end

return GameInviteRewardsBanner