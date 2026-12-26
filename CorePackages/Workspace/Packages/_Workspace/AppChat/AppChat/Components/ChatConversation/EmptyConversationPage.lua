local AppChat = script:FindFirstAncestor("AppChat")

local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)

local loadFoundationCloudAsset = require(AppChat.Utils.loadFoundationCloudAsset)
local foundationCloudAsset = loadFoundationCloudAsset("pictograms/chat")
local foundationCloudAsset2 = loadFoundationCloudAsset("pictograms/voice_chat")

local function EmptyConversationPage()
	local tokens = useTokens()
	local isChatUserMessagesEnabled = useIsChatUserMessagesEnabled()

	return React.createElement(
		Foundation.View,
		{ tag = "size-full" },
		{
			ChatIcon = React.createElement(Foundation.Image, {
				Image = if isChatUserMessagesEnabled then foundationCloudAsset2 else foundationCloudAsset,
				imageStyle = tokens.Color.Content.Emphasis,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.new(0, 320, 0, 320),
				tag = "position-center-center anchor-center-center",
			}),
		}
	)
end

return React.memo(EmptyConversationPage)