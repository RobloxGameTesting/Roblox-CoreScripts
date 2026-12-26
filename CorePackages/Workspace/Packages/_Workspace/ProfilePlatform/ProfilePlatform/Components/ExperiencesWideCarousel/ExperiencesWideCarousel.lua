local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local IXPService = game:GetService("IXPService")
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local CollectionCarousel = require(parent.CollectionViews).CollectionCarousel
local CollectionHeader = require(parent.CollectionViews).CollectionHeader
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local NetworkingGames = require(ProfilePlatform.Networking.NetworkingGames)
local useSendItemImpressions = require(ProfilePlatform.Hooks.useSendItemImpressions)
local formatExperienceDetailsForImpressions = require(ProfilePlatform.Hooks.formatExperienceDetailsForImpressions)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents
local useNavigation = require(parent.Navigation).useNavigation
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local AppPage = require(parent.RobloxAppEnums).AppPage

local GameVotesRodux = require(parent.GameVotesRodux)
local SetGameVotes = GameVotesRodux.GameVotes.SetGameVotes
local Url = require(parent.Http).Url

local myRoduxNetworkingImpl = require(ProfilePlatform.Networking.myRoduxNetworkingImpl)

local GameTile = require(parent.GameTile)
local GameTileView = GameTile.GameTileView
local GameTileViewConfig = GameTile.GameTileViewConfig
local GameStats = GameTile.GameStats
local formatExperienceThumbnail = GameTile.formatExperienceThumbnail

local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local UIBlox = require(parent.UIBlox)
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset

local ContentType = require(parent.UnifiedLogging).ContentType

local defineFastFlag = game:DefineFastFlag("ExperiencesOnProfileIxpEnabled", false)
local defineFastString = game:DefineFastString("ExperiencesOnProfileIxpLayer", "")

local set = {}

local function chunkList(universeIds, p: number)
	local universeIds2 = {}
	local sum = 1
	while sum <= #universeIds do
		local universeIds3 = {}
		for i = sum, math.min(sum + p - 1, #universeIds) do
			table.insert(universeIds3, universeIds[i])
		end
		table.insert(universeIds2, universeIds3)
		sum += p
	end
	return universeIds2
end

local function formatVotePercent(upVotes: number?, downVotes: number?): string? -- 1 equivalent call inferred from this helper
	local upVotes2 = math.max(0, upVotes or 0)
	local downVotes2 = math.max(0, downVotes or 0)
	local sum = upVotes2 + downVotes2

	if sum == 0 then
		return nil
	end

	local rounded = math.floor(upVotes2 / sum * 100 + 0.5)
	return tostring(rounded) .. "%"
end

local function getGameVotes(myRoduxNetworkingImpl, universeId: string) -- 1 equivalent call inferred from this helper
	local text = string.format("%sv1/games/%s/votes", Url.GAME_URL, universeId)
	return myRoduxNetworkingImpl(text, "GET")
end

local function ExperiencesWideCarousel(props)
	local sideMargin, fn = useDynamicSizeMargin()
	local designTokens = useDesignTokens()
	local textSizeOffset = useTextSizeOffset()
	local localization = useLocalization({ title = TextKeys.Experiences })

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(0)

	local dispatch = useDispatch()

	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext and profileWrapperContext.profileId
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local EventNames = require(ProfilePlatform.Analytics.EventNames)
	local roactService = useRoactService(RoactAnalyticsCommonGameEvents)
	local navigation = useNavigation()

	local result = useSelector(function(p)
		return getDeepValue(p, "GameVotes") or {}
	end)

	local experiences = (useProfileJsonComponent(Enums.Components.Experiences) or {}).experiences or {}

	local universeIds = React.useMemo(function()
		local universeIds = {}
		for _, experience in ipairs(experiences) do
			if experience.universeId ~= nil then
				table.insert(universeIds, tostring(experience.universeId))
			end
		end
		return universeIds
	end, { experiences })

	React.useEffect(function()
		if #universeIds == 0 then
			return
		end
	end, { universeIds })

	local result2 = useSelector(function(p)
		return getDeepValue(p, "ProfilePlatform.Games.byGameId") or {}
	end)

	local ref = React.useRef({
		key = "",
		at = 0,
	})

	React.useEffect(function()
		if #universeIds == 0 then
			return
		end

		local now = os.clock()
		local text = table.concat(universeIds, ",")
		local current = ref.current
		if text == current.key and now - current.at < 2 then
			return
		end

		ref.current = {
			key = text,
			at = now,
		}

		local universeIds2 = {}
		for _, universeId in universeIds do
			if not set[universeId] and result2[universeId] == nil then
				table.insert(universeIds2, universeId)
			end
		end

		for _, keys in chunkList(universeIds2, 10) do
			dispatch(NetworkingGames.GetExperiencesDetails.API(keys)):catch(function()
				for _, key in keys do
					set[key] = true
				end
			end)
		end

		local len = math.min(6, #universeIds)
		for i = 1, len do
			local universeId = universeIds[i]
			if result[universeId] == nil then
				getGameVotes(myRoduxNetworkingImpl, universeId):andThen(function(p) -- inferred equivalent call
					local responseBody = p.responseBody
					if responseBody ~= nil and responseBody.upVotes ~= nil and responseBody.downVotes ~= nil then
						dispatch(
							SetGameVotes(
								universeId,
								if responseBody.upVotes < 0 then 0 else responseBody.upVotes,
								if responseBody.downVotes < 0 then 0 else responseBody.downVotes
							)
						)
					end
				end)
					:catch(function() end)
			end
		end
	end, { universeIds, result2, result })

	local items = React.useMemo(function()
		local result = {}
		for _, universeId in universeIds do
			local entry = result2[universeId]
			if entry then
				table.insert(result, entry)
			end
		end
		return result
	end, { universeIds, result2 })

	local formattedExperienceDetails = React.useMemo(function()
		return formatExperienceDetailsForImpressions(items)
	end, { items })

	local sendItemImpressions = useSendItemImpressions(
		formattedExperienceDetails,
		2,
		ContentType.Game,
		1,
		"ExperiencesWideCarousel"
	)

	local callback = React.useCallback(
		function(
			experienceId: string,
			position: number,
			ccu: number?,
			votePercentage: string?,
			upVotes: number?,
			downVotes: number?,
			visits: number?
		)
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.ExperienceOpened, {
				profileUserId = profileId,
				experienceId = experienceId,
				position = position,
				row = 1,
				ccu = ccu or 0,
				votePercentage = votePercentage,
				upVotes = upVotes or 0,
				downVotes = downVotes or 0,
				visits = visits or 0,
				section = "Experiences",
				layoutType = "Wide",
			})
		end,
		{ profileAnalyticsContext, profileId }
	)

	local renderItem = React.useCallback(function(props2, layoutOrder: number, size)
		local image = formatExperienceThumbnail(nil, props2.rootPlaceId)

		local footerMetadata = React.createElement(GameStats, {
			stats = {
				playerCount = props2.playing or 0,
				totalUpVotes = result[props2.experienceId] and result[props2.experienceId].upVotes or 0,
				totalDownVotes = result[props2.experienceId] and result[props2.experienceId].downVotes or 0,
			},
			isGridTile = true,
			gameTileLayoutType = "Wide",
		})

		return React.createElement("Frame", {
			Size = size,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		}, {
			Tile = React.createElement(GameTileView, {
				Size = UDim2.fromScale(1, 1),
				image = image,
				title = props2.name,
				imageAspectRatio = GameTileViewConfig.getImageAspectRatio("Wide"),
				footerMetadata = footerMetadata,
				isHovered = false,
				onActivated = function()
					local entry = result[props2.experienceId]
					local formattedVotePercent = entry and formatVotePercent(entry.upVotes, entry.downVotes) or nil -- inferred equivalent call
					callback(
						props2.experienceId,
						layoutOrder,
						props2.playing,
						formattedVotePercent,
						entry and entry.upVotes or 0,
						entry and entry.downVotes or 0,
						0
					)

					local len = #items
					roactService.reportOpenGameDetailFromProfile(
						props2.rootPlaceId,
						layoutOrder,
						len,
						props2.experienceId,
						AppPage.ProfilePlatform,
						props.layoutOrder,
						1,
						nil
					)

					dispatch(
						OpenGameDetails(props2.experienceId, navigation, {
							mountAsFullView = false,
							showBackButton = true,
						})
					)
				end,
				hidePlayButton = true,
				isContained = false,
			}),
		}), "EXP_Tile"
	end, {
		callback,
		state,
		sideMargin,
		dispatch,
		navigation,
		roactService,
		props.layoutOrder,
		items,
		result,
	})

	local getItemHeight = React.useCallback(function(p: number)
		if state3 ~= p then
			setState3(p)
		end
		local tileHeight = GameTileViewConfig.getTileHeight(
			designTokens,
			p,
			"Wide",
			false,
			false,
			false,
			textSizeOffset,
			nil,
			nil,
			nil,
			nil,
			nil
		)
		return tileHeight
	end, { designTokens, textSizeOffset, state3 })

	local callback2 = React.useCallback(function(p: number, p2: number): number
		local clamped = math.max(0, p - p2 * 2)
		return math.max(1, (clamped - 12) / 2)
	end, {})

	React.useEffect(function()
		if state <= 0 then
			return
		end

		local result = callback2(state, sideMargin)
		local clamped = 0
		if #items > 2 then
			local value = 60 / (result + 12)
			clamped = math.clamp(value, 0, 0.5)
		end
		setState2(clamped)
	end, { state, sideMargin, items, callback2 })

	React.useEffect(function()
		if #items > 0 then
			local list = {}
			local len = math.min(2, #items)
			for i = 1, len do
				table.insert(list, i)
			end
			sendItemImpressions(list)
		end
	end, { items, sendItemImpressions })

	React.useEffect(function()
		if #items > 0 and defineFastFlag then
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
		end
	end, { items })

	if #items == 0 then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		[React.Change.AbsoluteSize] = function(guiObject)
			fn(guiObject)
			setState(guiObject.AbsoluteSize.X)
		end,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 16),
		}),
		Header = React.createElement("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, sideMargin),
				PaddingRight = UDim.new(0, sideMargin),
			}),
			Content = React.createElement(CollectionHeader, {
				LayoutOrder = 1,
				title = localization.title,
				hideButton = true,
			}),
		}),
		CollectionCarousel = React.createElement(CollectionCarousel, {
			LayoutOrder = 2,
			title = nil,
			items = items,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			numColumns = 2,
			fractionalItemAmount = #items > 2 and state2 or 0,
			columnGap = 12,
			sideMargin = sideMargin,
		}),
	})
end

return React.memo(ExperiencesWideCarousel)