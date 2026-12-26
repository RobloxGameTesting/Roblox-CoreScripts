local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatComposerImagesFirst = require(BuildExperience.Flags.FFlagBuildChatComposerImagesFirst)
local FFlagBuildChatPreviewImages = require(BuildExperience.Flags.FFlagBuildChatPreviewImages)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local CaptureTile = require(script.Parent.ChatAttachmentTile.CaptureTile)
local useAttachmentPreview = require(script.Parent.useAttachmentPreview)

local ScrollView = Foundation.ScrollView
local View = Foundation.View
local Visibility = Foundation.Enums.Visibility

local function ChatComposerAttachmentRow(props)
	local testId = props.testId or "ChatComposerAttachmentRow"
	local onRetryImage = props.onRetryImage

	local attachmentPreview
	if FFlagBuildChatPreviewImages then
		attachmentPreview = useAttachmentPreview(testId, FFlagBuildChatAttachmentTelemetry and "Composer" or nil)
	end

	local children = {}
	for layoutOrder, image in props.images do
		children[`Image-{layoutOrder}`] = React.createElement(CaptureTile, {
			LayoutOrder = layoutOrder,
			image = image,
			onActivated = if FFlagBuildChatPreviewImages then attachmentPreview.getOpenImagePreview(image) else nil,
			onRetry = if onRetryImage ~= nil
				then function()
					onRetryImage(layoutOrder)
				end
				else nil,

			onRemove = function()
				props.onRemoveImage(layoutOrder)
			end,
			testId = `{testId}.Image.{layoutOrder}`,
		})
	end

	return React.createElement(ScrollView, {
		tag = "size-full-0 auto-y",
		scroll = {
			AutomaticSize = Enum.AutomaticSize.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			CanvasSize = UDim2.fromScale(0, 1),
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = Visibility.None,
		},

		selection = { Selectable = false },
		testId = testId,
	}, {
		Content = React.createElement(
			View,
			{ tag = "row align-y-center gap-small auto-xy padding-large" },
			{
				ResourceList = if props.resourceList ~= nil
					then React.createElement(View, {
						LayoutOrder = if FFlagBuildChatComposerImagesFirst then 2 else 1,
						tag = "auto-xy",
					}, props.resourceList)
					else nil,

				Images = if #props.images > 0
					then React.createElement(View, {
						LayoutOrder = if FFlagBuildChatComposerImagesFirst then 1 else 2,
						tag = "row gap-small auto-xy",
					}, children)
					else nil,
			}
		),

		ImagePreview = if FFlagBuildChatPreviewImages then attachmentPreview.sheet else nil,
	})
end

return ChatComposerAttachmentRow