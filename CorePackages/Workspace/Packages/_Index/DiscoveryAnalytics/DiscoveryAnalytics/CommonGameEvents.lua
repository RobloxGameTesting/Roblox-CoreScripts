local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")

local Context = require(DiscoveryAnalytics.Constants).Context
local buttonClick = require(parent.Analytics.buttonClick)
local gameDetailReferral = require(DiscoveryAnalytics.Events.gameDetailReferral)
local gamePlayIntent = require(DiscoveryAnalytics.Events.gamePlayIntent)
local joinGameInPlacesList = require(DiscoveryAnalytics.Events.joinGameInPlacesList)
local openModalFromGameTile = require(DiscoveryAnalytics.Events.openModalFromGameTile)
local peopleListInteractionV2 = require(DiscoveryAnalytics.Events.peopleListInteractionV2)
local peopleListViewGameDetail = require(DiscoveryAnalytics.Events.peopleListViewGameDetail)
local touchSwipe = require(DiscoveryAnalytics.Events.touchSwipe)
local AppPage = require(parent.RobloxAppEnums).AppPage
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SessionType = RobloxAppSessionization.SessionType
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession

local SharedFlags = require(parent.SharedFlags)

local FFlagProfilePlatformFavoritesEnableGameDetailAnalytics = SharedFlags.FFlagProfilePlatformFavoritesEnableGameDetailAnalytics
local FFlagProfilePlatformImproveGameDetailsAnalytics = SharedFlags.FFlagProfilePlatformImproveGameDetailsAnalytics
local FFlagEnableTopSongsSort = SharedFlags.FFlagEnableTopSongsSort
local FFlagLuaAppSduiHomePageSupport = SharedFlags.FFlagLuaAppSduiHomePageSupport

local CommonGameEvents = {}

function CommonGameEvents.get(p, p2, object)
	local dict = {
		[AppPage.Home] = "home",
		[AppPage.Games] = "games",
		[AppPage.SearchPage] = "gameSearch",
		[AppPage.GameDetail] = "gameDetails",
		[AppPage.Chat] = "chat",
		[AppPage.SongDetail] = FFlagEnableTopSongsSort and "songDetails" or nil,
		ChartsSortDetail = "games",
		HomeSortDetail = FFlagLuaAppSduiHomePageSupport and "home" or nil,
	}

	local function getPageName(key) -- 10 equivalent calls inferred from this helper
		local entry = dict[key]
		if entry then
			return entry
		end
		return key
	end

	local function startGameDetailSourceSession() -- 7 equivalent calls inferred from this helper
		SetGamePlaySession(p, SessionType.StructuralIdentifier.GameDetailSource, false)
	end

	local function startGamePlayFromFriendsListSession() -- 1 equivalent call inferred from this helper
		SetGamePlaySession(p, SessionType.StructuralIdentifier.GamePlayFromFriendsList, true)
	end

	local functions = {}

	function functions.reportSeeAllWithId(aValue, gameSetTargetId, pos)
		local v = {
			aType = "touch",
			aValue = tostring(aValue),
			gameSetTargetId = gameSetTargetId,
			pos = tonumber(pos),
		}

		object:setRBXEventStream("SeeAll", "gamesPageInteraction", v)
	end

	function functions.reportFilterChangeWithId(aValue, gameSetTargetId, pos)
		local v = {
			aType = "touch",
			aValue = tostring(aValue),
			gameSetTargetId = gameSetTargetId,
			pos = tonumber(pos),
		}

		object:setRBXEventStream("SFMenu", "gamesPageInteraction", v)
	end

	local function reportGameDetailReferralWithId(
		pg,
		pid,
		gameSetTypeId,
		gameSetTargetId,
		sortPos,
		pos,
		tis,
		isAd,
		nativeAdData,
		universeId,
		navigationUniverseId,
		appliedFilters,
		topicDataPosition,
		isSdui,
		positionInRow,
		rowNumber,
		rowOnPage,
		heroUnitId,
		loadSource,
		tileType,
		sortSubId,
		analyticsData,
		seeAllFlag
	)
		local robloxLocaleId = LocalizationService.RobloxLocaleId
		startGameDetailSourceSession() -- inferred equivalent call
		local v = {
			pg = pg,
			tis = tis,
			sortPos = sortPos,
			pid = pid,
			ad = isAd and "yes" or "no",
			isAd = isAd,
			nativeAdData = nativeAdData or "",

			universeId = universeId,
			navigationUniverseId = navigationUniverseId,
			pos = pos,
			gameSetTypeId = gameSetTypeId,
			gameSetTargetId = gameSetTargetId,
			locale = robloxLocaleId,
			appliedFilters = appliedFilters,
			topicDataPosition = topicDataPosition or pos,
			isSdui = isSdui,
			positionInRow = positionInRow,
			rowNumber = rowNumber,
			rowOnPage = rowOnPage,
			heroUnitId = heroUnitId,
			loadSource = loadSource,
			tileType = tileType,
			sortSubId = sortSubId,
			analyticsData = analyticsData,
			seeAllFlag = seeAllFlag or 0,
		}
		gameDetailReferral(object, pg, v)
	end

	function functions.reportOpenGameDetailWithId(
		pid,
		gameSetTypeId,
		gameSetTargetId,
		sortPos,
		pos,
		tis,
		isAd,
		value: string?,
		universeId,
		p,
		navigationUniverseId,
		appliedFilters,
		topicDataPosition,
		isSdui,
		positionInRow,
		rowNumber,
		rowOnPage,
		heroUnitId,
		loadSource,
		tileType,
		sortSubId,
		analyticsData,
		seeAllFlag
	)
		reportGameDetailReferralWithId(
			getPageName(p), -- inferred equivalent call
			pid,
			gameSetTypeId,
			gameSetTargetId,
			sortPos,
			pos,
			tis,
			isAd,
			value or "",
			universeId,
			navigationUniverseId,
			appliedFilters,
			topicDataPosition,
			isSdui,
			positionInRow,
			rowNumber,
			rowOnPage,
			heroUnitId,
			loadSource,
			tileType,
			sortSubId,
			analyticsData,
			seeAllFlag
		)
	end

	function functions.reportOpenGameDetailFromGameDetail(pid, pos, tis, flag, nativeAdData, universeId, p, refId)
		local pageName = getPageName(p) -- inferred equivalent call
		local ad = flag and "yes" or "no"
		local v = {
			pg = pageName,
			pos = pos,
			tis = tis,
			sortPos = 0,
			refId = refId,
			pid = pid,
			ad = ad,
			nativeAdData = nativeAdData or "",
			src = "recommended",

			universeId = universeId,
		}

		gameDetailReferral(object, pageName, v)
	end

	if FFlagProfilePlatformFavoritesEnableGameDetailAnalytics then
		function functions.reportOpenGameDetailFromProfile(pid, pos, tis, universeId, p, sortPos, rowOnPage, p3)
			local pageName = getPageName(p) -- inferred equivalent call
			startGameDetailSourceSession() -- inferred equivalent call

			local v = {
				ad = "no",
				friendId = if FFlagProfilePlatformImproveGameDetailsAnalytics then p3 else nil,
				pg = pageName,
				pid = pid,
				pos = pos,
				rowOnPage = rowOnPage,
				sortPos = sortPos,
				tis = tis,
				universeId = universeId,
			}

			gameDetailReferral(object, pageName, v)
		end
	end

	if FFlagProfilePlatformImproveGameDetailsAnalytics then
		function functions.reportOpenGameDetailFromProfileContext(pid, universeId, p, friendId, p3)
			startGameDetailSourceSession() -- inferred equivalent call

			local v = {
				ad = "no",
				friendId = friendId,
				pg = getPageName(p), -- inferred equivalent call
				pid = pid,
				universeId = universeId,
			}

			gameDetailReferral(object, p3, v)
		end
	end

	function functions.reportOpenGameDetailFromSearch(
		pid,
		pos,
		tis,
		flag,
		nativeAdData,
		universeId,
		p,
		sortPos,
		gameSetTypeId,
		rowOnPage,
		topicDataPosition,
		tileType,
		seeAllFlag
	)
		local pageName = getPageName(p) -- inferred equivalent call
		startGameDetailSourceSession() -- inferred equivalent call
		local v = {
			pg = getPageName(p), -- inferred equivalent call
			tis = tis,
			pid = pid,
			ad = flag and "yes" or "no",
			nativeAdData = nativeAdData or "",

			universeId = universeId,
			pos = pos,
			sortPos = sortPos,
			gameSetTypeId = gameSetTypeId,
			rowOnPage = rowOnPage,
			topicDataPosition = topicDataPosition or pos,
			tileType = tileType,
			seeAllFlag = seeAllFlag or 0,
		}

		gameDetailReferral(object, pageName, v)
	end

	function functions.reportOpenGameDetailFromPeopleList(
		friendId,
		position,
		absolutePosition,
		pid,
		universeId,
		fromWhere,
		p
	)
		local pageName = getPageName(AppPage.Home) -- inferred equivalent call
		startGameDetailSourceSession() -- inferred equivalent call

		local v = {
			pg = pageName,
			friendId = friendId,
			position = position,
			absolutePosition = absolutePosition,
			pid = pid,
			universeId = universeId,
			fromWhere = fromWhere,
		}

		gameDetailReferral(object, p, v)
	end

	function functions.reportOpenGameDetailFromChat(pid, conversationId, universeId, p)
		local pageName = getPageName(AppPage.Chat) -- inferred equivalent call
		startGameDetailSourceSession() -- inferred equivalent call

		local v = {
			pg = pageName,
			pid = pid,
			universeId = universeId,
			conversationId = conversationId,
		}
		gameDetailReferral(object, p, v)
	end

	function functions.reportPeopleListInteraction(p, p3, p4, p5, p6, p7)
		peopleListInteractionV2(
			p2.EventStream,
			p,
			p3,
			p4,
			p6,
			p5,
			p7
		)
	end

	function functions.reportViewProfileFromPeopleList(p, p3, p4, p5, p6)
		peopleListViewGameDetail(
			p2.EventStream,
			p,
			p3,
			p4,
			p5,
			p6
		)
	end

	function functions.reportPeopleListJoinGame(
		friendId,
		position,
		absolutePosition,
		placeId,
		rootPlaceId,
		gameInstanceId,
		inGameFriendCount,
		joinAttemptId,
		source
	)
		startGamePlayFromFriendsListSession() -- inferred equivalent call

		local userId = tostring(Players.LocalPlayer.UserId)
		local v = {
			uid = userId,
			friendId = friendId,
			position = position,
			absolutePosition = absolutePosition,
			rootPlaceId = rootPlaceId,
			gameInstanceId = gameInstanceId,
			inGameFriendCount = inGameFriendCount,
			joinAttemptId = joinAttemptId,
			source = source,
		}
		object:setRBXEventStream("contactFriendFinder", "joinGameInPeopleList", v)
		local peopleListInHomePage = Context.PeopleListInHomePage
		gamePlayIntent(object, peopleListInHomePage, {
			placeId = placeId,
			rootPlaceId = rootPlaceId,
			joinAttemptId = joinAttemptId,
			friendId = friendId,
		})
	end

	function functions.reportJoinGameInPlacesList(friendId, placeId, rootPlaceId, p, joinAttemptId)
		joinGameInPlacesList(p2.EventStream, friendId, placeId, rootPlaceId, p, joinAttemptId)
		local gamePlayIntentInPlacesList = Context.GamePlayIntentInPlacesList
		gamePlayIntent(object, gamePlayIntentInPlacesList, {
			placeId = placeId,
			rootPlaceId = rootPlaceId,
			joinAttemptId = joinAttemptId,
			friendId = friendId,
		})
	end

	if FFlagEnableTopSongsSort then
		function functions.reportOpenGameDetailFromSongDetail(
			pid,
			pos,
			tis,
			flag,
			nativeAdData,
			universeId,
			p,
			refSongId
		)
			startGameDetailSourceSession() -- inferred equivalent call
			local pageName = getPageName(p) -- inferred equivalent call
			local ad = flag and "yes" or "no"
			local v = {
				pg = pageName,
				pos = pos,
				tis = tis,
				sortPos = 0,
				refSongId = refSongId,
				pid = pid,
				ad = ad,
				nativeAdData = nativeAdData or "",
				src = "songDetails",

				universeId = universeId,
			}

			gameDetailReferral(object, pageName, v)
		end
	end

	function functions.reportOpenModalFromGameTileForPlacesList(p)
		openModalFromGameTile(p2.EventStream, p)
	end

	function functions.reportButtonClicked(a, b)
		buttonClick(p2.EventStream, a, b)
	end

	function functions.reportTouchSearchInsteadForPlayerNamed(player, name)
		buttonClick(p2.EventStream, getPageName(name), "searchInsteadForPlayerNamed", player) -- inferred equivalent call
	end

	function functions.reportTouchSwipe(input, p, p3, p4)
		touchSwipe(p2.EventStream, input, p, p3, p4)
	end

	return functions
end

return CommonGameEvents