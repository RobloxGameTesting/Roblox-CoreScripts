local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AssetCardView = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardView)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local toMomentAssetCardProps = require(script.Parent.toMomentAssetCardProps)
local useMomentShareCardViewModel = require(script.Parent.useMomentShareCardViewModel)

local FFlagAppChatMomentShareCardHideMomentsGlyph = require(AppChat.Flags.FFlagAppChatMomentShareCardHideMomentsGlyph)

local function MomentAssetCard(props)
	local momentShareCardViewModel = useMomentShareCardViewModel({
		momentId = props.momentId,
		targetIdType = props.targetIdType,
		openMomentsDeepLink = props.openMomentsDeepLink,
	})
	local localization = useLocalization({
		errorText = "Feature.Chat.Label.ContentLoadingFailed",
		unavailableText = "Feature.Moments.Label.MomentUnavailableDefault",
	})

	return React.createElement(
		AssetCardView,
		toMomentAssetCardProps(momentShareCardViewModel, {
			groupShape = props.groupShape,
			mediaRef = props.mediaRef,
			errorText = localization.errorText,
			unavailableText = localization.unavailableText,
			showMomentsGlyph = not FFlagAppChatMomentShareCardHideMomentsGlyph,
		})
	)
end

return React.memo(MomentAssetCard)