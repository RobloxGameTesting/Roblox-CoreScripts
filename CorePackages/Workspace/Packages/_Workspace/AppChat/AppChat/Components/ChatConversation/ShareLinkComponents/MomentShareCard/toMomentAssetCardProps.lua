local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local AssetCardTypes = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardTypes)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local MomentDetailsStatus = require(script.Parent.MomentDetailsStatus)
local MomentShareCardView = require(script.Parent.MomentShareCardView)

local IconName = Foundation.Enums.IconName
local Status = AssetCardTypes.Status

local loadings = {
	[MomentDetailsStatus.Loading] = Status.Loading,
	[MomentDetailsStatus.Ready] = Status.Ready,
	[MomentDetailsStatus.Unavailable] = Status.Error,
	[MomentDetailsStatus.Locked] = Status.Error,
	[MomentDetailsStatus.Error] = Status.Error,
}

local function toMomentAssetCardProps(data, data2)
	local loading = loadings[data.status] or Status.Loading

	return {
		status = loading,
		errorText = if loading ~= Status.Error then nil
			elseif data.status == MomentDetailsStatus.Error then data2.errorText
			else data2.unavailableText,
		groupShape = data2.groupShape,
		mediaRef = data2.mediaRef,
		media = {
			image = if data.hasMedia then data.posterContent else nil,
			aspectRatio = 1,
			isLoading = not data.isPosterLoaded,
			overlayIcon = if data.isVideo then IconName.PlayLarge else nil,
			onActivated = data.onActivated,
			isSelectable = data.selectable,
		},
		footer = {
			titleText = data.username,
			isTitleLoading = data.isUsernameLoading,
			subtitleText = data.metadataText,
			subtitleIcon = if data2.showMomentsGlyph then IconName.Moments else nil,
			isSubtitleLoading = data.isMetadataLoading,
			onActivated = data.onActivated,
		},
	}
end

return toMomentAssetCardProps