local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local UserInputService = game:GetService("UserInputService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local VersionHistoryContainer = require(BuildExperience.Components.VersionHistory.VersionHistoryContainer)
local FriendsOnlyShareDialog = require(BuildExperience.Components.ShareAudience.FriendsOnlyShareDialog)
local ExperienceShareOverlays = require(BuildExperience.Components.ShareAudience.ExperienceShareOverlays)
local leaveExperience = require(BuildExperience.utils.leaveExperience)
local useExperienceShareFlow = require(BuildExperience.utils.useExperienceShareFlow)
local useSharePublishedExperience = require(BuildExperience.utils.sharePublishedExperience).useSharePublishedExperience
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)

local urlBuilder = if not FFlagBuildExperienceMonetizationNativeUI
	then require(parent.UrlBuilder).UrlBuilder.fromString(
		"create:dashboard/creations/experiences/{universeId}/monetization/developer-products"
	)
	else nil

local useCreatorCreditMenuItem = require(script.Parent.useCreatorCreditMenuItem)
local useCreatorCreditMenuItem2 = useCreatorCreditMenuItem.useCreatorCreditMenuItem
local FFlagBuildExperiencePrivateInvites = require(BuildExperience.Flags.FFlagBuildExperiencePrivateInvites)
local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local FFlagBuildExperienceOverflowMenuTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceOverflowMenuTelemetry)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local useGetAdCampaignEligibility = require(BuildExperience.Components.Ads.useGetAdCampaignEligibility)
local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)

local IconButton = Foundation.IconButton
local Menu = Foundation.Menu
local StatusIndicator = Foundation.StatusIndicator
local View = Foundation.View
local useScaledValue = Foundation.Hooks.useScaledValue

local BadgeVariant = Foundation.Enums.BadgeVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local releaseAnyFocus = require(parent.BuildExperiencePlaytestLaunch.releaseAnyFocus)

local defineFastInt = game:DefineFastInt("BuildOverflowMenuWidth", 172)

local function isItemPermitted(item, gamePermissions) -- 1 equivalent call inferred from this helper
	if gamePermissions == nil or item.requiredPermission == nil then
		return true
	end
	return gamePermissions[item.requiredPermission]
end

local function getSourceText(item, p) -- 1 equivalent call inferred from this helper
	return if item.getText ~= nil then item.getText(p) else item.text
end

local function sendOverflowMenuEvent(p, target, item: string?)
	local v = {
		isInExperience = game.GameId == 0 and "false" or "true",
	}
	if item ~= nil then
		v.item = item
	end
	sendBuildExperienceEvent(p, {
		universeId = target.universeId,
		placeId = target.placeId,
		conversationId = target.sessionId,
	}, v)
end

local function BuildOverflowMenuButton(props)
	local scaledValue = useScaledValue(defineFastInt)
	local openWebView = useOpenWebView()
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("version-history", props.target, state2 and props.target.placeId ~= nil)
	end
	local gamePermissions
	if FFlagBuildCheckGamePermissions then
		gamePermissions = useGamePermissions({
			universeId = props.target.universeId,
			isNewGame = props.target.isNewGameTarget,
		})
	end
	local experienceShareFlow = useExperienceShareFlow(props.target.universeId, props.target.placeId)

	local onShare = experienceShareFlow.onShare

	local sharePublishedExperience = useSharePublishedExperience(props.target.universeId)
	local state3, setState3 = React.useState(nil)
	local hasOnOpenCreatorCreditPage = props.onOpenCreatorCreditPage ~= nil

	local canOpenGetUsers = FFlagEnableBuildAdPromotion
		and props.onOpenGetUsersPage ~= nil
		and props.target.universeId ~= nil
		and props.target.universeId ~= 0
	local getAdCampaignEligibility
	if FFlagEnableBuildAdPromotion then
		getAdCampaignEligibility = useGetAdCampaignEligibility(if canOpenGetUsers then props.target.universeId else nil)
	end
	local userEligible = getAdCampaignEligibility ~= nil and getAdCampaignEligibility.userEligible == true
	local isUniversePublic = getAdCampaignEligibility ~= nil
		and getAdCampaignEligibility.universeEligible == true
		and props.isUniversePublic == true
	local getUsersFreeCreditsRemaining = adCampaignEligibilityUtils.freeCreditsRemaining(getAdCampaignEligibility)
	local v = props.target.universeId == nil and hasOnOpenCreatorCreditPage
	local isDisabled = props.isDisabled == true or props.target.universeId == nil and not v
	local hasPublishedTurn = props.hasPublishedTurn == true

	local v2 = FFlagBuildExperienceSuggestedContentRating
		and props.hasPublishAttention == true
		and not isDisabled
		and (gamePermissions == nil or gamePermissions.canPublish and gamePermissions.canEdit)

	local result = React.useMemo(
		function()
			if props.target.universeId == nil then
				return nil
			end
			return {
				universeId = props.target.universeId,
				placeId = props.target.placeId,
				sessionId = props.target.sessionId,
				shareAudience = experienceShareFlow.audience,
				isNewGameTarget = props.target.isNewGameTarget,
				hasPublishedTurn = hasPublishedTurn,
				hasPublishedVersion = props.hasPublishedVersion == true,
				canOpenGetUsers = canOpenGetUsers,
				getUsersUserEligible = userEligible,
				getUsersUniverseEligible = isUniversePublic,
				getUsersFreeCreditsRemaining = getUsersFreeCreditsRemaining,
			}
		end,
		{
			props.target.universeId,
			props.target.placeId,
			props.target.sessionId,
			experienceShareFlow.audience,
			props.target.isNewGameTarget,
			hasPublishedTurn,
			props.hasPublishedVersion,
			canOpenGetUsers,
			userEligible,
			isUniversePublic,
			getUsersFreeCreditsRemaining,
		}
	)
	local items = props.store.useItems(result)
	local texts = {}
	if result ~= nil then
		for _, item in items do
			for _, item2 in item.items do
				texts[item2.id] = getSourceText(item2, result) -- inferred equivalent call
				local trailingText = if item2.getTrailingText ~= nil then item2.getTrailingText(result) else nil
				if trailingText ~= nil then
					texts[item2.id .. ":trailing"] = trailingText
				end
			end
		end
	end
	local localization = useLocalization(texts)
	local creatorCreditMenuItem = useCreatorCreditMenuItem2({
		onOpenCreatorCreditPage = props.onOpenCreatorCreditPage,
	})

	local function getItemText(item) -- 1 equivalent call inferred from this helper
		return localization[item.id]
	end

	local function getItemTrailing(item) -- 1 equivalent call inferred from this helper
		if item.getTrailingText == nil then
			return nil
		end
		local trailingText = item.getTrailingText(result)
		if trailingText == nil then
			return nil
		end
		return { type = "Badge", text = localization[item.id .. ":trailing"], variant = BadgeVariant.Standard }
	end

	local function buildMenuItems()
		local menuItems = {}
		if not isDisabled then
			if result ~= nil then
				for _, item in items do
					local menuItem = { items = {} }
					for _, item2 in item.items do
						local disabled
						if not isItemPermitted(item2, gamePermissions) then -- inferred equivalent call
							disabled = true
						elseif item2.isDisabled ~= nil then
							disabled = item2.isDisabled(result)
						end

						local item3 = {
							id = item2.id,
							text = getItemText(item2), -- inferred equivalent call
							icon = item2.icon,
							isDisabled = disabled,
							trailing = if FFlagBuildExperienceSuggestedContentRating and v2 and item2.id == "publish"
								then {
									type = "StatusIndicator",
									variant = StatusIndicatorVariant.Emphasis,
								}
								else getItemTrailing(item2), -- inferred equivalent call
						}

						table.insert(menuItem.items, item3)
					end
					table.insert(menuItems, menuItem)
				end
			end

			if hasOnOpenCreatorCreditPage then
				table.insert(menuItems, { items = { creatorCreditMenuItem.item } })
			end
		end
		return menuItems
	end

	local menuItems = buildMenuItems()

	local onActivated = React.useCallback(
		function()
			if isDisabled then
				return
			end
			local focusedTextBox = UserInputService:GetFocusedTextBox()
			if focusedTextBox then
				focusedTextBox:ReleaseFocus()
			end
			if FFlagBuildExperienceOverflowMenuTelemetry and not state then
				sendOverflowMenuEvent("OVERFLOW_MENU_OPEN", props.target)
			end
			setState(function(flag)
				return not flag
			end)
			if props.onActivated then
				props.onActivated()
			end
		end,
		{
			isDisabled,
			props.onActivated,
			if FFlagBuildExperienceOverflowMenuTelemetry then state else nil,
			if FFlagBuildExperienceOverflowMenuTelemetry then props.target else nil,
		}
	)

	local onPressedOutside = React.useCallback(function()
		setState(false)
	end, {})

	local onActivated2 = React.useCallback(
		function(id)
			local focusedTextBox = UserInputService:GetFocusedTextBox()
			if focusedTextBox then
				focusedTextBox:ReleaseFocus()
			end
			if FFlagBuildExperienceOverflowMenuTelemetry then
				sendOverflowMenuEvent("OVERFLOW_MENU_ITEM_CLICK", props.target, tostring(id))
			end
			if hasOnOpenCreatorCreditPage and creatorCreditMenuItem ~= nil and id == creatorCreditMenuItem.item.id then
				creatorCreditMenuItem.activate()
				setState(false)
				return
			end
			if result == nil then
				return
			end
			for _, item in items do
				for _, item2 in item.items do
					if item2.id == id then
						local v = if item2.onActivated then item2.onActivated(result) else nil
						if v ~= nil then
							if v.type == "openPage" then
								if v.page == "monetization" and not FFlagBuildExperienceMonetizationNativeUI then
									openWebView(
										urlBuilder({ universeId = result.universeId }),
										LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB
									)
								elseif props.onAction then
									props.onAction(v)
								end
							elseif v.type == "openInvitePicker" or v.type == "openInviteManagement" then
								if props.onAction then
									props.onAction(v)
								end
							elseif v.type == "openGetUsers" then
								if props.onOpenGetUsersPage then
									props.onOpenGetUsersPage()
								end
							elseif v.type == "openVersionHistory" then
								releaseAnyFocus()
								setState2(true)
							elseif v.type == "share" then
								if FFlagBuildExperiencePrivateInvites then
									onShare()
								elseif v.placeId ~= nil then
									sharePublishedExperience(v.placeId)
								end
							elseif v.type == "confirmFriendsShare" then
								setState3(v.placeId)
							elseif v.type == "leaveExperience" then
								setState(false)
								leaveExperience()
								return
							end
						end
						setState(false)
						return
					end
				end
			end
		end,
		{
			items,
			result,
			openWebView,
			props.onAction,
			props.onOpenGetUsersPage,
			onShare,
			sharePublishedExperience,
			hasOnOpenCreatorCreditPage,
			creatorCreditMenuItem,
			if FFlagBuildExperienceOverflowMenuTelemetry then props.target else nil,
		}
	)

	local callback = React.useCallback(function()
		setState2(false)
	end, {})

	local v3 = if FFlagBuildPublishSheetReturnOnBack
		then React.useCallback(function()
			setState2(false)
			if props.onAction then
				props.onAction({
					type = "openPage",
					page = "publish",
					onReturn = function()
						setState2(true)
					end,
				})
			end
		end, { props.onAction })
		else nil

	local onShare2 = React.useCallback(function()
		setState3(nil)
		if state3 ~= nil then
			sharePublishedExperience(state3)
		end
	end, { state3, sharePublishedExperience })

	local onCancel = React.useCallback(function()
		setState3(nil)
	end, {})

	local versionHistory
	if state2 and props.target.placeId ~= nil then
		versionHistory = React.createElement(VersionHistoryContainer, {
			universeId = props.target.universeId,
			placeId = props.target.placeId,
			sessionId = props.target.sessionId,
			isOpen = true,
			onClose = callback,
			onAgentRollbackStarted = callback,
			onOpenPublish = if FFlagBuildPublishSheetReturnOnBack and props.onAction ~= nil then v3 else nil,
			testId = "build-version-history",
		})
	end

	local button = React.createElement(IconButton, {
		icon = props.icon,
		variant = ButtonVariant.Utility,
		size = InputSize.Medium,
		isCircular = true,
		isDisabled = isDisabled,
		onActivated = onActivated,
		testId = "build-header-overflow-button",
	})

	return React.createElement(React.Fragment, nil, {
		Menu = React.createElement(
			Menu,
			{
				isOpen = state and not isDisabled,
				items = menuItems,
				side = PopoverSide.Bottom,
				size = InputSize.Large,
				align = PopoverAlign.End,
				onPressedOutside = onPressedOutside,
				onActivated = onActivated2,
				LayoutOrder = props.layoutOrder,
				width = UDim.new(0, scaledValue),
			},
			if FFlagBuildExperienceSuggestedContentRating then React.createElement(
				View,
				{ tag = "auto-xy" },
				{
					Button = button,
					PublishAttention = if v2
						then React.createElement(StatusIndicator, {
							variant = StatusIndicatorVariant.Emphasis,
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.fromScale(1, 0),
							ZIndex = 2,
							testId = "build-header-overflow-button.PublishAttention",
						})
						else nil,
				}
			) else button
		),

		ShareOverlays = if FFlagBuildExperiencePrivateInvites
			then React.createElement(ExperienceShareOverlays, {
				activeDialog = experienceShareFlow.activeDialog,
				hasShareError = experienceShareFlow.hasShareError,
				onCancel = experienceShareFlow.onCancelDialog,
				onConfirmFriends = experienceShareFlow.onConfirmFriends,
				onConfirmPlaytesters = experienceShareFlow.onConfirmPlaytesters,
			})
			else nil,

		FriendsOnlyShareDialog = if not FFlagBuildExperiencePrivateInvites and state3 ~= nil
			then React.createElement(FriendsOnlyShareDialog, {
				onCancel = onCancel,
				onShare = onShare2,
			})
			else nil,

		VersionHistory = versionHistory,
	})
end

return BuildOverflowMenuButton