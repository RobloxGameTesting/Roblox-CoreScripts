local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local AssetCardView = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardView)
local useGenericShareLinkAssetCardViewModel = require(script.Parent.useGenericShareLinkAssetCardViewModel)

local function GenericShareLinkAssetCard(node)
	local genericShareLinkAssetCardViewModel = useGenericShareLinkAssetCardViewModel(node)
	return React.createElement(AssetCardView, genericShareLinkAssetCardViewModel)
end

return React.memo(GenericShareLinkAssetCard)