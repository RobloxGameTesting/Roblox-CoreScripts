local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildExperienceMyCreationsLongPressMenu = require(BuildExperience.Flags.FFlagBuildExperienceMyCreationsLongPressMenu)
local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local FFlagBuildExperienceUnreadDotPolish = require(BuildExperience.Flags.FFlagBuildExperienceUnreadDotPolish)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)

local AttentionDotSlot = if FFlagBuildExperienceUnreadDotPolish
	then require(BuildExperience.Components.AttentionDotSlot.AttentionDotSlot)
	else nil

local descriptionWithGroupIcon = require(BuildExperience.utils.descriptionWithGroupIcon)
local ExperienceResultsLoadingSkeleton = require(script.Parent.ExperienceResultsLoadingSkeleton)
local ExperienceRowActionsMenu = require(script.Parent.ExperienceRowActionsMenu)
local useMyCreationsResults = require(script.Parent.useMyCreationsResults)

local v = CreatorAgentChat.FFlagBuildExperienceGameListLiveHeader and FFlagBuildExperienceStepList

local Badge = Foundation.Badge
local List = Foundation.List
local StatusIndicator = Foundation.StatusIndicator
local View = Foundation.View
local useMeasurableRef = Foundation.Hooks.useMeasurableRef

local BadgeShape = Foundation.Enums.BadgeShape
local BadgeSize = Foundation.Enums.BadgeSize
local BadgeVariant = Foundation.Enums.BadgeVariant
local InputSize = Foundation.Enums.InputSize
local LineClamp = Foundation.Enums.LineClamp
local ListItemInputType = Foundation.Enums.ListItemInputType
local StatusIndicatorShape = Foundation.Enums.StatusIndicatorShape
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local function useRowActionsMenu()
	local measurableRef = useMeasurableRef(Vector2.zero, Vector2.zero)
	local rowActions, setRowActions = React.useState(nil)
	local isOpen, setIsOpen = React.useState(false)
	local open = React.useCallback(function(target, position: Vector2, isAtPointer: boolean)
		measurableRef.current:SetPosition(position)
		setRowActions({
			target = target,
			isAtPointer = isAtPointer,
		})
		setIsOpen(true)
	end, { measurableRef })
	local close = React.useCallback(function()
		setIsOpen(false)
	end, {})
	return {
		rowActions = rowActions,
		anchor = measurableRef.current,
		isOpen = isOpen,
		open = open,
		close = close,
	}
end

local function ExperienceListItem(props)
	local leading = React.useMemo(function()
		return {
			type = nil,
			iconName = props.gameIcon,
			iconVariant = nil,
		}
	end, { props.gameIcon })
	local onActivated = React.useCallback(
		function()
			props.onOpenChat({
				universeId = props.universeId,
				placeId = props.placeId,
				sessionId = props.sessionId,
				experienceName = props.experienceName,
				creatorName = props.creatorName,
				gameIcon = props.gameIcon,
			})
			if FFlagBuildExperienceUnreadService and props.hasUnseenAttention == true then
				props.onRowOpened(props.universeId)
			end
		end,
		{
			props.creatorName,
			props.experienceName,
			props.gameIcon,
			props.hasUnseenAttention or false,
			props.onOpenChat,
			props.onRowOpened or false,
			props.placeId,
			props.sessionId,
			props.universeId,
		}
	)
	local onLongPress = props.onLongPress
	local callback
	if FFlagBuildExperienceMyCreationsLongPressMenu then
		callback = React.useCallback(
			function(guiObject, input)
				if onLongPress == nil then
					return
				end
				local v = {
					universeId = props.universeId,
					placeId = props.placeId,
					sessionId = props.sessionId,
					experienceName = props.experienceName,
					creatorName = props.creatorName,
					gameIcon = props.gameIcon,
				}

				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					onLongPress(v, Vector2.new(input.Position.X, input.Position.Y), true)
				else
					onLongPress(v, guiObject.AbsolutePosition + Vector2.new(guiObject.AbsoluteSize.X, 0), false)
				end
			end,
			{
				onLongPress,
				props.creatorName,
				props.experienceName,
				props.gameIcon,
				props.placeId,
				props.sessionId,
				props.universeId,
			}
		)
	end
	local hasUnseenAttention = FFlagBuildExperienceUnreadService and props.hasUnseenAttention == true
	local trailing = React.useMemo(function()
		if props.visibilityLabel == nil and not hasUnseenAttention then
			return nil
		end

		return React.createElement(
			View,
			{
				tag = if FFlagBuildExperienceUnreadService
					then {
						["row align-y-center auto-xy"] = true,
						["gap-large"] = hasUnseenAttention,
					}
					else "row align-y-center auto-xy",
			},
			{
				AttentionDot = if hasUnseenAttention
					then (if FFlagBuildExperienceUnreadDotPolish then React.createElement(AttentionDotSlot, {
						LayoutOrder = 2,
						testId = `{props.testIdPrefix}.AttentionDot.{props.universeId}`,
					}) else React.createElement(StatusIndicator, {
						LayoutOrder = 2,
						variant = StatusIndicatorVariant.Emphasis,
						shape = StatusIndicatorShape.Circle,
						testId = `{props.testIdPrefix}.AttentionDot.{props.universeId}`,
					}))
					else nil,

				VisibilityBadge = if props.visibilityLabel ~= nil
					then React.createElement(Badge, {
						LayoutOrder = if FFlagBuildExperienceUnreadService then 1 else nil,
						text = props.visibilityLabel,
						shape = BadgeShape.Box,
						size = BadgeSize.Small,
						variant = BadgeVariant.Neutral,
						testId = `{props.testIdPrefix}.VisibilityBadge.{props.universeId}`,
					})
					else nil,
			}
		)
	end, { props.testIdPrefix, props.universeId, props.visibilityLabel, hasUnseenAttention })

	local flag = callback ~= nil and onLongPress ~= nil

	return React.createElement(List.Item, {
		LayoutOrder = props.LayoutOrder,
		leading = leading,
		title = props.experienceName,
		description = descriptionWithGroupIcon(props.description, props.isGroupGame, props.creatorName),
		lineClamp = if v then { description = LineClamp.OneLine } else nil,
		testId = `{props.testIdPrefix}.ExperienceRow.{props.universeId}`,
		onActivated = onActivated,
		onSecondaryActivated = if flag then callback else nil,
		input = if flag then ListItemInputType.None else nil,
		trailing = trailing,
	})
end

local memo = React.memo(ExperienceListItem)

local function rowHasPublishAttention(items, rowActions): boolean -- 1 equivalent call inferred from this helper
	if rowActions == nil then
		return false
	end
	for _, item in items do
		if item.universeId == rowActions.target.universeId then
			return item.hasPublishAttention == true
		end
	end
	return false
end

local function ExperienceResultsList(props)
	local testIdPrefix = props.testIdPrefix or "MyCreationsTab"
	local firstResultLayoutOrder = props.firstResultLayoutOrder or 1
	local clone = table.clone(props.leadingItems or {})
	local onOpenConfigurationPage = props.onOpenConfigurationPage
	local v

	if FFlagBuildExperienceMyCreationsLongPressMenu then
		local rowActionsMenu = useRowActionsMenu()
		if onOpenConfigurationPage ~= nil then
			v = rowActionsMenu
		end
	end
	local rowActions = if v ~= nil then v.rowActions else nil

	if props.hasDisplayedResult and props.hasDisplayedItems then
		for i, item in props.items do
			local text = "U" .. item.universeId
			local layoutOrder = i + firstResultLayoutOrder - 1
			clone[text] = React.createElement(memo, {
				LayoutOrder = layoutOrder,
				sessionId = item.sessionId,
				universeId = item.universeId,
				placeId = item.placeId,
				experienceName = item.experienceName,
				creatorName = item.creatorName,
				description = item.description,
				visibilityLabel = item.visibilityLabel,
				gameIcon = item.gameIcon,
				isGroupGame = item.isGroupGame,
				hasUnseenAttention = item.hasUnseenAttention,
				onOpenChat = props.onOpenChat,
				onRowOpened = props.onRowOpened,
				onLongPress = if v ~= nil then v.open else nil,
				testIdPrefix = testIdPrefix,
			})
		end
	elseif props.listStatus == "NotReady" or props.hasPendingSummary then
		for i = 1, 2 do
			clone[`Loading{i}`] = React.createElement(ExperienceResultsLoadingSkeleton, {
				LayoutOrder = i + firstResultLayoutOrder - 1,
				index = i,
				testIdPrefix = testIdPrefix,
			})
		end
	elseif props.listStatus == "Failed" then
		clone.Error = React.createElement(List.Item, {
			LayoutOrder = firstResultLayoutOrder,
			title = props.loadError,
		})
	end
	if props.failedLoadMore then
		clone.LoadMoreError = React.createElement(List.Item, {
			LayoutOrder = #props.items + firstResultLayoutOrder,
			title = props.loadError,
			testId = `{testIdPrefix}.LoadMoreError`,
			onActivated = props.retryLoadMore,
		})
	end
	if v ~= nil then
		clone.RowActionsMenu = React.createElement(ExperienceRowActionsMenu, {
			target = if rowActions ~= nil then rowActions.target else nil,
			anchor = if rowActions ~= nil then v.anchor else nil,
			isAtPointer = if rowActions ~= nil then rowActions.isAtPointer else nil,
			hasPublishAttention = if FFlagBuildExperienceSuggestedContentRating
				then rowHasPublishAttention(props.items, rowActions) -- inferred equivalent call
				else nil,

			isOpen = v.isOpen,
			onClose = v.close,
			onOpenConfigurationPage = onOpenConfigurationPage,
		})
	end

	return React.createElement(List.Root, {
		hasDivider = false,
		isContained = {
			isContained = false,
			hasMargin = false,
		},
		size = InputSize.Large,
	}, clone)
end

return React.memo(ExperienceResultsList)