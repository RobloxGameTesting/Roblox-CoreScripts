local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatCompactMessageAttachments = require(BuildExperience.Flags.FFlagBuildChatCompactMessageAttachments)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local escapeRichText = require(BuildExperience.utils.escapeRichText)
local ChatImagePreviewList = require(script.Parent.ChatImagePreviewList)
local ChatMessageAttachmentList = require(script.Parent.ChatMessageAttachmentList)
local ChatResourceAttachmentList = require(script.Parent.ChatResourceAttachmentList)
local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback

local Menu = Foundation.Menu
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useTokens = Foundation.Hooks.useTokens

local v = { affordance = StateLayerAffordance.None }

local function useEscapedRichText(messageText: string) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		return escapeRichText(messageText)
	end, { messageText })
end

local function UserMessageBubble(props)
	local tokens = useTokens()
	local text = useEscapedRichText(props.messageText) -- inferred equivalent call

	return React.createElement(Text, {
		LayoutOrder = props.LayoutOrder,
		cornerRadius = UDim.new(0, tokens.Size.Size_500),
		onSecondaryActivated = props.onSecondaryActivated,
		stateLayer = if props.onSecondaryActivated ~= nil then v else nil,
		Text = text,
		RichText = true,
		tag = "auto-xy padding-medium text-body-medium text-wrap text-align-x-left bg-shift-200 content-emphasis",
		testId = props.testId,
	})
end

local function CopyableUserMessageBubble(props)
	local localization = useLocalization({ copyText = LocalizationStrings.CHAT_COPY_TEXT })
	local isOpen, setIsOpen = React.useState(false)
	local triggerFeedback = useTriggerFeedback()
	local items = {
		{
			id = "copy-text",
			icon = IconName.TwoStackedSquares,
			text = localization.copyText,
		},
	}

	return React.createElement(Menu, {
		LayoutOrder = props.LayoutOrder,
		align = PopoverAlign.End,
		isOpen = isOpen,
		items = items,
		onActivated = function(kind: string)
			if kind == "copy-text" then
				default:setClipboardText({
					context = "Build-UserMessage",
					text = props.messageText,
				})
			end
			setIsOpen(false)
		end,
		onPressedOutside = function()
			setIsOpen(false)
		end,
		side = PopoverSide.Bottom,
		size = InputSize.Medium,
	}, {
		Bubble = React.createElement(UserMessageBubble, {
			LayoutOrder = 1,
			messageText = props.messageText,
			onSecondaryActivated = function()
				triggerFeedback("Default", "SecondaryActivated")
				setIsOpen(true)
			end,
			testId = "ChatUserMessage.Bubble",
		}),
	})
end

local function ChatUserMessage(props)
	local text = props.message.text
	local resourceAttachments = props.message.resourceAttachments or {}
	local hasImages = props.message.images ~= nil and #props.message.images > 0
	local flag = #resourceAttachments > 0

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row gap-small size-full-0 auto-y",
	}, {
		Spacer = React.createElement(View, {
			LayoutOrder = 1,
			tag = "fill",
		}),
		Message = React.createElement(
			View,
			{
				LayoutOrder = 2,
				Size = UDim2.new(0.78, 0, 0, 0),
				tag = FFlagBuildChatCompactMessageAttachments and "col align-x-right gap-small auto-y"
					or "col align-x-right gap-xsmall auto-y",
			},
			{
				Attachments = if FFlagBuildChatCompactMessageAttachments and (hasImages or flag)
					then React.createElement(ChatMessageAttachmentList, {
						LayoutOrder = 1,
						images = props.message.images or {},
						resourceAttachments = resourceAttachments,
						testId = "ChatUserMessage.Attachments",
					})
					else nil,

				ResourceAttachments = if not FFlagBuildChatCompactMessageAttachments and flag
					then React.createElement(ChatResourceAttachmentList, {
						alignRight = true,
						LayoutOrder = 1,
						attachments = resourceAttachments,
						testId = "ChatUserMessage.ResourceAttachments",
					})
					else nil,

				Images = if not FFlagBuildChatCompactMessageAttachments and hasImages
					then React.createElement(ChatImagePreviewList, {
						alignRight = true,
						LayoutOrder = if flag then 2 else 1,
						images = props.message.images,
						testId = "ChatUserMessage.Images",
					})
					else nil,

				Bubble = if text ~= ""
					then React.createElement(CopyableUserMessageBubble, {
						LayoutOrder = if FFlagBuildChatCompactMessageAttachments then 2
							elseif flag and hasImages then 3
							else 2,

						messageText = text,
					})
					else nil,
			}
		),
	})
end

return React.memo(ChatUserMessage)