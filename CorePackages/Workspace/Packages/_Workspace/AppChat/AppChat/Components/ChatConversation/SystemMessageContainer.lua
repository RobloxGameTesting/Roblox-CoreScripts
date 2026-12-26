local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialCards = require(parent.SocialCards)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local memo = React.memo
local Cryo = require(parent.Cryo)
local useStyle = require(parent.UIBlox).Core.Style.useStyle

local getFFlagDebugAppChat = require(AppChat.Flags.getFFlagDebugAppChat)

local CardContainer = require(script.Parent.CardContainer)
local SystemMessage = require(script.Parent.SystemMessage)

local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatDomLocatorFoundationMigration = require(AppChat.Flags.FFlagAppChatDomLocatorFoundationMigration)
local DomLocators = require(AppChat.Utils.DomLocators)

local v = {
	cards = nil,
	text = "",
	parentWidth = 0,
	showDateTime = false,
	senderTargetId = nil,
}

local function getCardComponentTypes(cards)
	local types = {}
	if not cards then
		return types
	end

	for _, card in cards do
		local components = card.components
		if components then
			for _, component in components do
				if component.type then
					table.insert(types, component.type)
				end
			end
		end
	end

	return types
end

function SystemMessageContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()

	local state, setState = React.useState(false)
	local callback = React.useCallback(function()
		if getFFlagDebugAppChat() then
			setState(function(flag)
				return not flag
			end)
		end
	end, { setState })

	if GetFFlagEnableSocialCards() and joined.cards then
		local testId
		if FFlagDebugAppChatEnableDomLocators then
			local cardComponentTypes = getCardComponentTypes(joined.cards)
			if #cardComponentTypes > 0 then
				testId = DomLocators.chatConversationSystemMessageCard(cardComponentTypes)
			end
		end

		return React.createElement(CardContainer, {
			cards = joined.cards,
			senderTargetId = joined.senderTargetId,
			conversationId = joined.conversationId,
			testId = testId,
		})
	end
	if FFlagAppChatDomLocatorFoundationMigration then
		return React.createElement(
			Foundation.View,
			{
				tag = "col size-full-0 auto-y align-x-center",
				onActivated = if getFFlagDebugAppChat() then callback else nil,
				testId = if FFlagDebugAppChatEnableDomLocators
					then DomLocators.chatConversationSystemMessage(joined.text)
					else nil,
			},
			{
				DateTime = joined.showDateTime and React.createElement(SystemMessage, {
					LayoutOrder = 1,
					Text = joined.sent:GetLongRelativeTime(),
					maxWidth = 1000,
				}),
				SystemMessage = React.createElement(SystemMessage, {
					LayoutOrder = 2,
					Text = joined.text,
					maxWidth = joined.parentWidth * 0.75,
				}),
				Notice = state and React.createElement(Foundation.Text, {
					tag = "auto-xy text-body-small",
					LayoutOrder = 3,
					Text = joined.messageId,
				}),
				debug = joined.debugElement or nil,
			}
		)
	end

	return React.createElement(getFFlagDebugAppChat() and "TextButton" or "Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Text = getFFlagDebugAppChat() and "" or nil,
		[React.Event.Activated] = if getFFlagDebugAppChat() then callback else nil,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		DateTime = joined.showDateTime and React.createElement(SystemMessage, {
			LayoutOrder = 1,
			Text = joined.sent:GetLongRelativeTime(),
			maxWidth = 1000,
		}),

		SystemMessage = React.createElement(SystemMessage, {
			LayoutOrder = 2,
			Text = joined.text,
			maxWidth = joined.parentWidth * 0.75,
		}),
		Notice = state and React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 3,
			Text = joined.messageId,
			TextColor3 = style.Theme.UIDefault.Color,
			TextTransparency = style.Theme.UIDefault.Transparency,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
		debug = joined.debugElement or nil,
	})
end

return memo(SystemMessageContainer)