local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Localization = require(parent.Localization)

local AssetCardTypes = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardTypes)
local AssetCardView = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardView)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)

local IconName = Foundation.Enums.IconName
local Status = AssetCardTypes.Status
local useAbbreviatedNumberLocalization = Localization.Hooks.useAbbreviatedNumberLocalization
local useLocalization = Localization.Hooks.useLocalization

local function GameAssetCard(props)
	local playerCount = useAbbreviatedNumberLocalization(props.gamePlayerCount)
	local localization = useLocalization({ errorText = "Feature.Chat.Label.ContentLoadingFailed" })

	local status
	if props.isError then
		status = Status.Error
	elseif props.isLoading then
		status = Status.Loading
	else
		status = Status.Ready
	end
	local flag = props.gameThumbnail ~= nil and props.gameThumbnail ~= ""

	local createElement = React.createElement

	local errorText = localization.errorText
	local groupShape = props.groupShape
	local mediaRef = props.mediaRef
	local layoutOrder = props.LayoutOrder
	local media = {
		image = if flag then Content.fromUri(props.gameThumbnail) else nil,
		aspectRatio = 16 / 9,
		onActivated = props.onThumbnailActivated,
		isSelectable = props.onThumbnailActivated ~= nil,
	}

	local gameName = props.gameName
	local isLoading = props.isLoading
	local gameStats = { rating = props.gameRating, playerCount = playerCount }
	local propsIsLoading = props.isLoading
	local onMetadataActivated = props.onMetadataActivated
	local action

	if props.onPlayButtonActivated then
		action = {
			icon = if props.playButtonLabel then nil else IconName.PlayLarge,
			label = props.playButtonLabel,
			variant = if props.playButtonLabel then Foundation.Enums.ButtonVariant.SubEmphasis else nil,
			onActivated = props.onPlayButtonActivated,
			isSelectable = true,
		}
	else
		action = nil
	end

	local footer = {
		titleText = gameName,
		isTitleLoading = isLoading,
		gameStats = gameStats,
		isGameStatsLoading = propsIsLoading,
		onActivated = onMetadataActivated,
		action = action,
	}

	local props2 = {
		status = status,
		errorText = errorText,
		groupShape = groupShape,
		mediaRef = mediaRef,
		LayoutOrder = layoutOrder,
		media = media,
		footer = footer,
	}

	return createElement(AssetCardView, props2)
end

return React.memo(GameAssetCard)