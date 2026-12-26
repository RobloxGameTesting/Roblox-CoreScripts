local HttpService = game:GetService("HttpService")
local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local UIBlox = require(parent.UIBlox)
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport
local PlayerTile = UIBlox.App.Tile.PlayerTile
local useStyle = UIBlox.Core.Style.useStyle
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment

local useLastInputMode = require(parent.FocusNavigationUtils).useLastInputMode
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local getRbxthumbWithTypeSizeAndOptions = require(parent.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local constants = require(parent.UserLib).Utils.Constants

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useContextualInfo = require(script.Parent.useContextualInfo)
local useSearchTileButtons = require(script.Parent.useSearchTileButtons)
local useProfileNames = require(script.Parent.useProfileNames)
local Responsive = require(parent.Responsive)

local SignalsReact = require(parent.SignalsReact)
local ProfileInsightsStore = require(parent.DataHydration.ProfileInsights).ProfileInsightsStore

local EventNames = require(UserSearch.Analytics.EventNames)
local LocalTypes = require(UserSearch.Common.LocalTypes)
local RoundCTAButton = require(UserSearch.Components.RoundCTAButton)
local Constants = require(UserSearch.Common.Constants)

local GraphQLServer = require(parent.GraphQLServer)

local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local FFlagBlendedSerpUserPresenceInLineEnabled = require(parent.SharedFlags).FFlagBlendedSerpUserPresenceInLineEnabled
local FFlagUserSearchAddFocusActionsSupport = require(parent.SharedFlags).FFlagUserSearchAddFocusActionsSupport

local FFlagLuaAppSearchPeopleUnifiedSchemaFields = require(parent.SharedFlags).FFlagLuaAppSearchPeopleUnifiedSchemaFields
local FFlagUserSearchPresenceStoreMigration = require(UserSearch.Flags.FFlagUserSearchPresenceStoreMigration)
local FFlagUserSearchUseProfileFrameThumbnail = require(UserSearch.Flags.FFlagUserSearchUseProfileFrameThumbnail)
local FFlagSduiUserSearchTile = require(parent.SharedFlags).FFlagSduiUserSearchTile

local FFlagPlayerSearchEnableOnlineFrequentsForAll = require(parent.SharedFlags).FFlagPlayerSearchEnableOnlineFrequentsForAll
local FFlagUserSearchUsePreviousUsernameMatch = require(parent.SharedFlags).FFlagUserSearchUsePreviousUsernameMatch
local FFlagUserSearchClassmatesInsight = require(parent.SharedFlags).FFlagUserSearchClassmatesInsight
local FFlagSocialPlayIarcRatingLogo = require(parent.SharedFlags).FFlagSocialPlayIarcRatingLogo

local useSearchTileJoinCard =
	if FFlagSocialPlayIarcRatingLogo then require(script.Parent.useSearchTileJoinCard) else nil

local RODUX_KEY = Constants.RODUX_KEY
local PresenceHelpers = require(UserSearch.Utils.PresenceHelpers)

local UserTileEventHandlers = require(parent.UserTile).UserTileEventHandlers

local function fn(id, shouldUseCompactTiles: boolean?) -- 1 equivalent call inferred from this helper
	if shouldUseCompactTiles then
		return getStandardSizeAvatarHeadShotRbxthumb(tostring(id), FFlagUserSearchUseProfileFrameThumbnail)
	end
	return getRbxthumbWithTypeSizeAndOptions(tostring(id), constants.RbxthumbTypes.Avatar, 720)
end

local function UserSearchTile(props)
	local ref = if FFlagUserSearchAddFocusActionsSupport then React.useRef(nil) else nil

	local ref2 = React.useRef(false)
	local ref3 = ref2
	local setDisabledForHold = React.useCallback(function(current: boolean)
		ref2.current = current
	end, {})

	local user = props.user
	local style = useStyle()
	local profileInsight

	if FFlagSduiUserSearchTile then
		local profileInsight2 = React.useMemo(function()
			local rankingStrategy = FFlagPlayerSearchEnableOnlineFrequentsForAll and "profile_info_boost" or nil
			return ProfileInsightsStore.get().GetProfileInsight(user.id, {
				rankingStrategy = rankingStrategy,
				count = if FFlagUserSearchClassmatesInsight and rankingStrategy then 3 else nil,
			})
		end, { user.id })
		profileInsight = SignalsReact.useSignalState(profileInsight2.data)
	else
		profileInsight = props.profileInsight
	end
	local v = props.enablePresenceIndicator and not props.shouldUseCompactTiles
	local size_250 = style.Tokens.Size.Size_250

	local userExperiment = useUserExperiment(
		{ AppUserLayers.OmniSearchResultsPageUXExposureLayer },
		function(dict): boolean
			local v = dict[AppUserLayers.OmniSearchResultsPageUXExposureLayer] or {}
			return v.userPresenceIndicator == "showPresenceInLine"
		end,
		false
	)

	local lastInputMode = useLastInputMode()

	local userPresence = if FFlagUserSearchPresenceStoreMigration
		then useGetPresenceByUserId(tostring(user.id))
		else useSelector(function(p)
			return getDeepValue(p, string.format("%s.Presence.byUserId.%s", RODUX_KEY, user.id)) or {}
		end)

	local contextualInfoDisplay, contextualInfoType = useContextualInfo({
		userId = user.id,
		previousUsernames = if FFlagUserSearchUsePreviousUsernameMatch then nil else user.previousUsernames,
		isPreviousUsernameMatch = if FFlagUserSearchUsePreviousUsernameMatch then user.isPreviousUsernameMatch else nil,
		searchKeyword = props.searchParameters.searchKeyword,
		profileInsight = profileInsight,
		shouldUseCompactTiles = props.shouldUseCompactTiles,
		userPresence = userPresence,
	})

	local isDirectional
	if FFlagUserSearchAddFocusActionsSupport then
		isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	end

	local function fn2(playerTileClick: string, options)
		if props.fireAnalyticsEvent then
			props.fireAnalyticsEvent(
				playerTileClick,
				Cryo.Dictionary.join(
					{
						playerId = user.id,
						tilePos = props.index,
						contextualInfoType = contextualInfoType,
						hasEmphasis = props.hasEmphasis,
						rowInSort = props.rowInSort,
						positionInRow = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then props.positionInRow else nil,
						feedRowNumber = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then props.feedRowNumber else nil,
						interactionUuid =
							if FFlagLuaAppSearchPeopleUnifiedSchemaFields then HttpService:GenerateGUID(false) else nil,
					},
					options or {}
				)
			)
		end
	end

	local function fn3()
		if ref3.current then
			ref3.current = false
			return
		end

		props.luaAppNavigation.navigateToUserInfo({
			userId = user.id,
			index = props.index,
			hasEmphasis = props.hasEmphasis,
			contextualInfoType = contextualInfoType,
			contextualInfoDisplay = contextualInfoDisplay,
		})

		fn2(EventNames.PlayerTileClick)
	end

	local searchTileJoinCard
	if FFlagSocialPlayIarcRatingLogo then
		searchTileJoinCard = useSearchTileJoinCard({
			userId = user.id,
			userPresence = userPresence,
			subpage = props.subpage,
		})
	end

	local buttons = useSearchTileButtons({
		userId = user.id,
		index = props.index,
		contextualInfoType = contextualInfoType,
		shouldUseCompactTiles = props.shouldUseCompactTiles,
		userPresence = userPresence,
		subpage = props.subpage,
		shouldAddFocusEventName = if FFlagUserSearchAddFocusActionsSupport then isDirectional else nil,
		onPlayActivated = if searchTileJoinCard then searchTileJoinCard.onPlayActivated else nil,
	}, fn2)

	local relevancyInfo = contextualInfoDisplay and {
		text = contextualInfoDisplay.text,
		fontStyle = style.Font.CaptionBody,
		icon = if props.shouldUseCompactTiles then nil else contextualInfoDisplay.icon,
		horizontalAlignment = if props.shouldUseCompactTiles then Enum.HorizontalAlignment.Center else nil,
		textXAlignment = if props.shouldUseCompactTiles then Enum.TextXAlignment.Center else nil,
	} or nil

	local profileNames = useProfileNames({ userId = user.id })

	local function fn4(userPresence, profileNames)
		if not profileNames or not profileNames.combinedName then
			return ""
		end
		if not userPresence or not PresenceHelpers.isUserOnline(userPresence.userPresenceType) then
			return profileNames.combinedName
		end
		local color = style.Theme.OnlineStatus.Color

		local rounded = math.round(color.R * 255)
		local rounded2 = math.round(color.G * 255)
		local rounded3 = math.round(color.B * 255)
		local text = `<font color="rgb({rounded},{rounded2},{rounded3})">● </font>`
		return text .. profileNames.combinedName
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = if FFlagSduiUserSearchTile then UDim2.fromScale(1, 1) else UDim2.fromScale(1, 0),
	}, {
		UserTile = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = if FFlagSduiUserSearchTile then UDim2.fromScale(1, 1) else UDim2.fromScale(1, 0),
			ZIndex = 1,
		}, {
			Tile = React.createElement(PlayerTile, {
				ref = if searchTileJoinCard then searchTileJoinCard.anchorRef else nil,
				buttonRef = if FFlagUserSearchAddFocusActionsSupport then ref else nil,
				tileSize = props.size,
				title = if v or userExperiment or FFlagBlendedSerpUserPresenceInLineEnabled
					then fn4(userPresence, profileNames)
					else profileNames and profileNames.combinedName,
				subtitle = profileNames and profileNames.username,
				thumbnail = fn(user.id, props.shouldUseCompactTiles), -- inferred equivalent call
				onActivated = fn3,
				buttons = if FFlagUserSearchAddFocusActionsSupport
					then (if isDirectional or props.shouldUseCompactTiles then nil else buttons)
					elseif props.shouldUseCompactTiles or lastInputMode == "Focus" then nil
					else buttons,

				relevancyInfo = relevancyInfo,
				Selectable = true,
				horizontalAlignment = if props.shouldUseCompactTiles then Enum.HorizontalAlignment.Center else nil,
				isCircular = props.shouldUseCompactTiles,
				thumbnailFrameSize = if props.shouldUseCompactTiles then UDim2.new(1, -size_250, 1, -size_250) else nil,

				openTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,
			}),

			GameJoinCardPopover = if searchTileJoinCard then searchTileJoinCard.popover else nil,
			UserTileEventHandlers = if FFlagUserSearchAddFocusActionsSupport and isDirectional
				then React.createElement(UserTileEventHandlers, {
					buttons = buttons,
					onTileActivated = fn3,
					tileRef = ref,
					setDisabledForHold = setDisabledForHold,
					disableRegularActionOnHoldIntent = true,
				})
				else nil,
		}),

		UserTileRoundCTAButton = if props.shouldUseCompactTiles and buttons and #buttons > 0 and (not FFlagUserSearchAddFocusActionsSupport or not isDirectional)
			then (if FFlagSduiUserSearchTile then React.createElement("Frame", {
				BackgroundTransparency = 1,
				ZIndex = 2,
				Size = UDim2.fromScale(1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
			}, {
				RoundCTAButton = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(style.Tokens.Size.Size_900, style.Tokens.Size.Size_900),
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -style.Tokens.Size.Size_250, 1, -style.Tokens.Size.Size_250),
				}, {
					RoundCTAButton = React.createElement(RoundCTAButton, {
						searchTileButtonProps = buttons[1],
						playerTileSize = props.size,
					}),
				}),
			}) else React.createElement("Frame", {
				BackgroundTransparency = 1,
				ZIndex = 2,
				Size = UDim2.fromOffset(style.Tokens.Size.Size_900, style.Tokens.Size.Size_900),
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.fromOffset(
					props.size.X.Offset - style.Tokens.Size.Size_250,
					props.size.X.Offset - style.Tokens.Size.Size_250
				),
			}, {
				RoundCTAButton = React.createElement(RoundCTAButton, {
					searchTileButtonProps = buttons[1],
					playerTileSize = props.size,
				}),
			}))
			else nil,
	})
end

return UserSearchTile