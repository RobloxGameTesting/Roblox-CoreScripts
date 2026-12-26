local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local Colors = require(parent.Style).Colors
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local CoPlayFooter = UIBlox.App.Tile.ExperienceTileMetadata.CoPlayFooter
local UserProfiles = require(parent.UserProfiles)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local DataHydration = require(parent.DataHydration)
local getAndFetchUserNamesByUserIds = DataHydration.UserProfile.getAndFetchUserNamesByUserIds
local useSignalState = require(parent.SignalsReact).useSignalState
local sortFriendsByPresenceAndRecencyFactory = require(GameTile.sortFriendsByPresenceAndRecencyFactory)

local FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix

local FFlagHomeFriendNamesUseUserProfileHydration = require(parent.SharedFlags).FFlagHomeFriendNamesUseUserProfileHydration

local function getUserIdsForFacePile(list) -- 2 equivalent calls inferred from this helper
	local userIds = {}
	for i = 1, #list do
		userIds[i] = list[i].userId
	end

	return userIds
end

local function getDisplayName(p, friendsSeparator: string) -- 2 equivalent calls inferred from this helper
	return Array.join(
		Array.map(p, function(p)
			return p.displayName
		end),
		friendsSeparator
	)
end

local function useFetchSortedDisplayNames(userIds)
	local result = {}
	if FFlagHomeFriendNamesUseUserProfileHydration then
		local text = table.concat(userIds, ",")
		local fetchUserNames = React.useMemo(function()
			return getAndFetchUserNamesByUserIds(string.split(text, ","))
		end, { text })
		local signalState = useSignalState(fetchUserNames)
		if signalState.status ~= DataHydration.DataStatus.NotReady then
			for _, userId in userIds do
				local name = signalState.namesByUserId[userId]
				if name then
					table.insert(result, { userId = userId, displayName = name.combinedName })
				end
			end
		end
		table.sort(result, sortFriendsByPresenceAndRecencyFactory("displayName"))
		return result
	end

	local userProfilesFetch = useUserProfilesFetch({
		userIds = userIds,
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
		skip = not userIds or #userIds == 0,
	})
	if userProfilesFetch and userProfilesFetch.data and userIds then
		for _, userId in userIds do
			table.insert(result, {
				userId = userId,
				displayName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, userId),
			})
		end
	end

	table.sort(result, sortFriendsByPresenceAndRecencyFactory("displayName"))
	return result
end

local function GridTileFriendFooter(props)
	local fontStyle = if props.useLargerFont then useStyle().Font.Body else useStyle().Font.CaptionHeader
	local size = useDesignTokens().Size
	local textSizeOffset = useTextSizeOffset()
	local localization = useLocalization({ friendsSeparator = "Feature.GameDetails.Label.FriendsSeparator" })

	local size_100 = size.Size_100
	if not props.showOnlineBorder then
		size_100 -= 3
	end

	if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
		local fetchSortedDisplayNames = useFetchSortedDisplayNames(props.friendUserIds or {})
		return (React.createElement("TextButton", {
			Size = UDim2.new(1, 0, 0, size.Size_500 + textSizeOffset),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			[React.Event.Activated] = props.onFriendFooterActivated,
			Selectable = false,
		}, {
			OnlineFriends = React.createElement(CoPlayFooter, {
				users = getUserIdsForFacePile(fetchSortedDisplayNames), -- inferred equivalent call
				labelText = getDisplayName(fetchSortedDisplayNames, localization.friendsSeparator), -- inferred equivalent call
				showEmphasisBorder = props.showOnlineBorder,
				faceGroupCount = 2,
				styleProps = {
					faceWidth = size.Size_500,
					faceHeight = size.Size_500,
					faceGroupGap = -size.Size_150,
					containerGap = size_100,
					badgeBorderWidth = 3,
					badgeHeight = size.Size_500,
					fontStyle = fontStyle,
					badgeSpacingLeading = size.Size_100,
					badgeSpacingTrailing = size.Size_100,
					badgeBackgroundColor = {
						Color = Colors.Smoke,
						Transparency = 0,
					},
					badgeContentColor = {
						Color = Colors.White,
						Transparency = 0,
					},
				},
			}),
		}))
	end
	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, size.Size_500 + textSizeOffset),
		BackgroundTransparency = 1,
	}, {
		OnlineFriends = React.createElement(CoPlayFooter, {
			users = getUserIdsForFacePile(props.friends or {}), -- inferred equivalent call
			labelText = getDisplayName(props.friends or {}, localization.friendsSeparator), -- inferred equivalent call
			showEmphasisBorder = props.showOnlineBorder,
			faceGroupCount = 2,
			styleProps = {
				faceWidth = size.Size_500,
				faceHeight = size.Size_500,
				faceGroupGap = -size.Size_150,
				containerGap = size_100,
				badgeBorderWidth = 3,
				badgeHeight = size.Size_500,
				fontStyle = fontStyle,
				badgeSpacingLeading = size.Size_100,
				badgeSpacingTrailing = size.Size_100,
				badgeBackgroundColor = {
					Color = Colors.Smoke,
					Transparency = 0,
				},
				badgeContentColor = {
					Color = Colors.White,
					Transparency = 0,
				},
			},
		}),
	})
end

return {
	GridTileFriendFooter = GridTileFriendFooter,
	getUserIdsForFacePile = getUserIdsForFacePile,
	getDisplayName = getDisplayName,
}