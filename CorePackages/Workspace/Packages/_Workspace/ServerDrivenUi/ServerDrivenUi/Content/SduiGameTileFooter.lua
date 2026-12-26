local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Localization = require(parent.Localization)
local abbreviateCount = Localization.abbreviateCount
local Foundation = require(parent.Foundation)
local FoundationImages = require(parent.FoundationImages)
local Images = FoundationImages.Images

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiGameTileActiveFriendsFooter = require(ServerDrivenUi.Content.SduiGameTileActiveFriendsFooter)
local SduiTileFooter = require(ServerDrivenUi.Content.SduiTileFooter)
local SduiInGameFriendsData = require(ServerDrivenUi.DataStore.SduiInGameFriendsData)

local FFlagLuaAppFixInlineSignalsReactPattern = require(parent.SharedFlags).FFlagLuaAppFixInlineSignalsReactPattern

local FFlagSduiGameTileUseFooterComponentAsDefault = require(parent.SharedFlags).FFlagSduiGameTileUseFooterComponentAsDefault
local FFlagSduiActiveFriendsFooterTreatment = require(parent.SharedFlags).FFlagSduiActiveFriendsFooterTreatment

local function SduiGameTileFooter(props)
	local signalState
	local getInGameFriendsByGame = SduiInGameFriendsData.getInGameFriendsByGame

	if FFlagLuaAppFixInlineSignalsReactPattern then
		local callback = React.useCallback(function(p): boolean
			local result = getInGameFriendsByGame(p)
			local entry = result[props.universeId]
			if entry then
				for _ in entry do
					return true
				end
			end
			return false
		end, { getInGameFriendsByGame, props.universeId })
		signalState = SignalsReact.useSignalState(callback)
	else
		signalState = SignalsReact.useSignalState(function(p): boolean
			local result = getInGameFriendsByGame(p)
			local entry = result[props.universeId]
			if entry then
				for _ in entry do
					return true
				end
			end
			return false
		end)
	end

	if (props.isSelected or props.isHovered) and props.ageRatingText and props.ageRatingText ~= "" then
		return React.createElement(SduiTileFooter, {
			leftText = props.ageRatingText,
			analyticsContext = props.analyticsContext,
			fontStyle = props.metadataFontStyle,
			testId = "--sdui-game-tile-footer-age-rating",
		})
	end

	if signalState then
		if FFlagSduiActiveFriendsFooterTreatment and props.activeFriendsFooterComponent then
			return props.activeFriendsFooterComponent
		end

		return React.createElement(SduiGameTileActiveFriendsFooter, {
			placeId = props.placeId,
			universeId = props.universeId,
			sduiContext = props.sduiContext,
			analyticsContext = props.analyticsContext,
			testId = "--sdui-game-tile-footer-active-friends",
			hideBorder = true,
		})
	end

	if
		(not FFlagSduiGameTileUseFooterComponentAsDefault or not props.useFooterComponentAsDefault)
		and props.ratingText
		and props.ratingText ~= ""
	then
		local sduiContext = props.sduiContext
		local ratingText = props.ratingText
		local iconsstatusgamesrating_small = if props.ratingText then Images["icons/status/games/rating_small"] else nil
		local iconsstatusgamespeopleplaying_small
		local rightText
		if props.playerCount ~= nil then
			rightText = props.playerCount == -1 and "--"
				or abbreviateCount(props.playerCount, sduiContext.dependencies.localization:GetLocale())
			iconsstatusgamespeopleplaying_small = Images["icons/status/games/people-playing_small"]
		end

		return React.createElement(SduiTileFooter, {
			sduiContext = props.sduiContext,
			leftText = ratingText,
			leftIcon = iconsstatusgamesrating_small,
			rightText = rightText,
			rightIcon = iconsstatusgamespeopleplaying_small,
			fontStyle = props.metadataFontStyle,
			testId = "--sdui-game-tile-footer-rating",
		})
	end
	return props.footerComponent
end

return React.memo(SduiGameTileFooter)