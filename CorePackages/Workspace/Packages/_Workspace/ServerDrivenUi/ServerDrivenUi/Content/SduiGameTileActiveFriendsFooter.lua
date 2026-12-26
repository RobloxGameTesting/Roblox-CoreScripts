local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorShape = Foundation.Enums.StatusIndicatorShape
local StatusIndicatorSize = Foundation.Enums.StatusIndicatorSize
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SduiTileFooter = require(ServerDrivenUi.Content.SduiTileFooter)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiParsers = SduiCoreSystem.SduiParsers
local UserProfiles = require(parent.UserProfiles)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local SduiInGameFriendsData = require(ServerDrivenUi.DataStore.SduiInGameFriendsData)
local DataHydration = require(parent.DataHydration)
local UserProfile = require(parent.DataHydration.UserProfile)
local getAndFetchUserNamesByUserIds = DataHydration.UserProfile.getAndFetchUserNamesByUserIds

local FFlagHomeFriendNamesUseUserProfileHydration = require(parent.SharedFlags).FFlagHomeFriendNamesUseUserProfileHydration
local FFlagSduiActiveFriendsFooterTreatment = require(parent.SharedFlags).FFlagSduiActiveFriendsFooterTreatment
local FFlagSduiGameTileFixFacePileZIndex = require(parent.SharedFlags).FFlagSduiGameTileFixFacePileZIndex

local function getUserIdsForFacePile(list, count: number) -- 1 equivalent call inferred from this helper
	local userIds = {}
	for i = 1, count do
		userIds[i] = list[i].userId
	end

	return userIds
end

local function getDisplayText(list, separator: string, count: number): string
	local displayNames = {}
	for i = 1, count do
		displayNames[i] = list[i].displayName
	end

	return table.concat(displayNames, separator)
end

local function getFormattedText(list, len: number, props): string?
	if len == 0 then
		return nil
	end

	local v
	if len == 1 then
		v = props.textFormatOne
	elseif len == 2 then
		v = props.textFormatTwo
	else
		v = props.textFormatMany
	end
	if not v or v == "" then
		return nil
	end

	local displayName = if list[1] then list[1].displayName else nil

	if not displayName and v:find("{name}", 1, true) then
		return nil
	end

	local v2 = {
		name = displayName or "",
		count = tostring(len - 1),
	}

	return (v:gsub("{(%w+)}", v2))
end

local function alphabeticalSort(a, b): boolean
	if not a.displayName then
		return false
	end
	if not b.displayName then
		return true
	end
	return a.displayName:lower() < b.displayName:lower()
end

local function getSortedFriendNames(userIds, signalState)
	local sortedFriendNames = {}
	if signalState.status == DataHydration.DataStatus.NotReady then
		return sortedFriendNames
	end
	for _, userId in userIds do
		local name = signalState.namesByUserId[tostring(userId)]
		if name then
			table.insert(sortedFriendNames, { userId = userId, displayName = name.combinedName })
		end
	end
	table.sort(sortedFriendNames, alphabeticalSort)
	return sortedFriendNames
end

local function getSortedFriendDisplayNames(userIds, userProfilesFetch)
	if not userIds or not userProfilesFetch or not userProfilesFetch.data then
		return {}
	end

	local result = {}
	for _, userId in userIds do
		table.insert(result, {
			userId = userId,
			displayName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, userId),
		})
	end

	table.sort(result, alphabeticalSort)
	return result
end

local function SduiGameTileActiveFriendsFooter(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local zIndex = props.zIndex
	local position = props.position

	local tokens = useTokens()

	local iconWidth = props.iconWidth or tokens.Size.Size_500

	local onActivated = React.useCallback(function(p)
		if props.onActivated then
			props.onActivated(p)
		else
			local safeParseCallback = SduiParsers.safeParseCallback({
				actionType = SduiActionType.OpenJoinFriends,
				actionParams = {
					placeId = props.placeId,
					universeId = props.universeId,
				},
			}, props.sduiContext, props.analyticsContext)
			if safeParseCallback then
				safeParseCallback(p)
			end
		end
	end, { props.placeId, props.universeId, props.analyticsContext, props.onActivated, props.sduiContext })

	local localization = useLocalization({ separator = "Feature.GameDetails.Label.FriendsSeparator" })

	local getInGameFriendsByGame = SduiInGameFriendsData.getInGameFriendsByGame

	local signalState = SignalsReact.useSignalState(getInGameFriendsByGame)
	local userIds = React.useMemo(function()
		local keys = {}
		for key, _ in signalState[props.universeId] or {} do
			table.insert(keys, key)
		end
		return keys
	end, { signalState, props.universeId })

	local userProfilesFetch = if FFlagHomeFriendNamesUseUserProfileHydration
		then nil
		else useUserProfilesFetch({
			userIds = userIds,
			query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
			skip = #userIds == 0,
		})

	local signalState2
	if FFlagHomeFriendNamesUseUserProfileHydration then
		local text = table.concat(userIds, ",")
		local fetchUserNames = React.useMemo(function()
			return getAndFetchUserNamesByUserIds(string.split(text, ","))
		end, { text })
		signalState2 = SignalsReact.useSignalState(fetchUserNames)
	end

	local list = React.useMemo(function()
		if signalState2 then
			return getSortedFriendNames(userIds, signalState2)
		end
		return getSortedFriendDisplayNames(userIds, userProfilesFetch)
	end, { userIds, userProfilesFetch, signalState2 })

	local maxAvatars = props.maxAvatars or 3
	local count = math.min(maxAvatars, #list)

	local text
	if FFlagSduiActiveFriendsFooterTreatment then
		text = getFormattedText(list, #userIds, props) or getDisplayText(
			list,
			localization.separator,
			count
		)
	else
		text = getDisplayText(list, localization.separator, count)
	end
	local userIds2 = getUserIdsForFacePile(list, count) -- inferred equivalent call
	local children = {}
	for i = 1, count do
		local userId = userIds2[i]
		children[`userId_{i}`] = React.createElement("ImageLabel", {
			LayoutOrder = i,
			BackgroundTransparency = 0,
			BackgroundColor3 = tokens.Color.Content.Muted.Color3,
			Image = `rbxthumb://type=AvatarHeadShot&id={userId}&w=100&h=100`,
			Size = UDim2.fromOffset(iconWidth, iconWidth),
			Position = UDim2.fromOffset((i - 1) * iconWidth / 2, 0),
			ZIndex = if FFlagSduiGameTileFixFacePileZIndex then count - i + 1 else nil,
		}, {
			BorderRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Border = if props.hideBorder
				then nil
				else React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = tokens.Color.System.Emphasis.Color3,
					Transparency = 0,
					Thickness = 1,
				}),
			PresenceDot = if FFlagSduiActiveFriendsFooterTreatment and props.showPresenceDot
				then React.createElement(StatusIndicator, {
					variant = StatusIndicatorVariant.Success,
					shape = StatusIndicatorShape.Circle,
					size = StatusIndicatorSize.XSmall,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.fromScale(1, 1),
				})
				else nil,
		})
	end

	return React.createElement(SduiTileFooter, {
		position = position,
		anchorPoint = anchorPoint,
		automaticSize = automaticSize,
		size = size,
		layoutOrder = layoutOrder,
		zIndex = zIndex,
		sduiContext = props.sduiContext,
		textIconGap =
			if FFlagSduiActiveFriendsFooterTreatment then props.textIconGap or tokens.Gap.Small else tokens.Gap.Small,

		leftText = text,
		leftTextFlexMode = Enum.UIFlexMode.Shrink,
		leftIconComponent = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, children),
		onActivated = onActivated,
		testId = props.testId,
	})
end

return React.memo(SduiGameTileActiveFriendsFooter)