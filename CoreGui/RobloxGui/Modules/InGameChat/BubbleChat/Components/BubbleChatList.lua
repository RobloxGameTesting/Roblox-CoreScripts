local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local ChatBubble = require(script.Parent.ChatBubble)
local Types = require(script.Parent.Parent.Types)

local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")

local BubbleChatList = Roact.Component:extend("BubbleChatList")

BubbleChatList.validateProps = t.strictInterface({
	userId = t.string,
	isVisible = t.optional(t.boolean),
	theme = t.optional(t.string),
	onLastBubbleFadeOut = t.optional(t.callback),
	chatSettings = Types.IChatSettings,
	renderFirstInsert = t.optional(t.callback),
	insertSize = t.optional(t.Vector2),

	messageIds = t.array(t.string),
})

BubbleChatList.defaultProps = { theme = "Light" }

function BubbleChatList.getDerivedStateFromProps(props, p)
	local bubbles = {}

	if p.bubbles then
		for _, bubble in ipairs(p.bubbles) do
			if not Cryo.List.find(props.messageIds, bubble.messageId) then
				table.insert(bubbles, {
					messageId = bubble.messageId,
					fadingOut = true,
				})
			end
		end
	end

	for _, messageId in ipairs(props.messageIds) do
		table.insert(bubbles, {
			messageId = messageId,
			fadingOut = false,
		})
	end

	return { bubbles = bubbles }
end

function BubbleChatList:init(p)
	if (not p.messageIds or #p.messageIds == 0) and p.onLastBubbleFadeOut then
		p.onLastBubbleFadeOut()
	end

	function self.onBubbleFadeOut(messageId)
		local filtered = Cryo.List.filter(self.state.bubbles, function(bubble)
			return bubble.messageId ~= messageId
		end)
		if #filtered == 0 and self.props.onLastBubbleFadeOut then
			self.props.onLastBubbleFadeOut()
		else
			self:setState({ bubbles = filtered })
		end
	end
end

function BubbleChatList:render()
	local children = {}
	local chatSettings = self.props.chatSettings

	children.Layout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, chatSettings.BubblesSpacing),
	})

	children.CaretPadding = chatSettings.TailVisible
		and self.props.showCarat
		and Roact.createElement("UIPadding", { PaddingBottom = UDim.new(0, 8) })

	for i, bubble in ipairs(self.state.bubbles) do
		local isMostRecent = i == #self.state.bubbles

		local renderFirstInsert = isMostRecent and self.props.renderFirstInsert or nil
		local insertSize = self.props.insertSize

		children["Bubble" .. bubble.messageId] = Roact.createElement(ChatBubble, {
			messageId = bubble.messageId,
			isMostRecent = isMostRecent,
			theme = self.props.theme,
			fadingOut = bubble.fadingOut,
			onFadeOut = self.onBubbleFadeOut,
			chatSettings = chatSettings,
			renderInsert = renderFirstInsert,
			insertSize = insertSize,
			showCarat = self.props.showCarat,
		})
	end

	return Roact.createElement("Frame", {
		Visible = self.props.isVisible,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, children)
end

local function mapStateToProps(props, p)
	return {
		messageIds = props.userMessages[p.userId] or {},
	}
end

return RoactRodux.connect(mapStateToProps)(BubbleChatList)