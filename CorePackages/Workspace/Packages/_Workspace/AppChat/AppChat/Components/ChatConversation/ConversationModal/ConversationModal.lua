local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local useEffect = React.useEffect
local useMemo = React.useMemo
local useStyle = UIBlox.Core.Style.useStyle
local ButtonStack = UIBlox.App.Button.ButtonStack
local enum = UIBlox.App.Button.Enum

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local v = {
	bodyText = "Placeholder body",

	onHeightChanged = function(_) end,
	onAccepted = nil,
	onDenied = nil,
}

local function ConversationModal(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style
	local tokens = useTokens()
	local isInExperience = useIsInExperience()

	local size_1000 = joinedStyle.Tokens.Size.Size_1000
	local size_500 = joinedStyle.Tokens.Size.Size_500
	local chatPagePadding = useChatPagePadding()

	useEffect(function()
		return function()
			joined.onHeightChanged(0)
		end
	end, {})

	local buttons = useMemo(function()
		local list = {}
		if joined.denyText then
			table.insert(list, {
				buttonType = enum.ButtonType.Secondary,
				props = {
					onActivated = joined.onDenied,
					text = joined.denyText,
					isDisabled = joined.loading,
				},
			})
		end
		if joined.acceptText then
			table.insert(list, {
				buttonType = enum.ButtonType.PrimarySystem,
				props = {
					onActivated = joined.onAccepted,
					text = joined.acceptText,
					isDisabled = joined.loading,
				},
			})
		end
		return list
	end, { joined.acceptText, joined.denyText, joined.loading, joined.onDenied, joined.onAccepted })

	return React.createElement("Frame", {
		Name = "ConversationModal",
		BackgroundTransparency = if isInExperience
			then tokens.Color.OverMedia.OverMedia_100.Transparency
			else joinedStyle.Theme.SystemPrimaryContent.Transparency,
		BackgroundColor3 = if isInExperience
			then tokens.Color.OverMedia.OverMedia_100.Color3
			else joinedStyle.Theme.SystemPrimaryContent.Color,
		BorderSizePixel = 0,
		LayoutOrder = joined.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		[React.Change.AbsoluteSize] = function(guiObject)
			joined.onHeightChanged(guiObject.AbsoluteSize.Y)
		end,
	}, {
		ContentPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, if joined.paddingTop ~= nil then joined.paddingTop else size_500),
			PaddingBottom = UDim.new(0, if joined.paddingBottom ~= nil then joined.paddingBottom else size_500),
			PaddingLeft = UDim.new(0, chatPagePadding.left),
			PaddingRight = UDim.new(0, chatPagePadding.right),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, if joined.verticalSpacing ~= nil then joined.verticalSpacing else size_500),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),
		Body = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			TextSize = joinedStyle.Tokens.FontSize.FontSize_300,
			FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = joined.bodyText,
			TextWrapped = true,
			TextColor3 = joinedStyle.Theme.TextDefault.Color,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
		Buttons = if #buttons > 0
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, size_1000),
			}, {
				ButtonStack = React.createElement(ButtonStack, {
					forcedFillDirection = Enum.FillDirection.Horizontal,
					buttons = buttons,
				}),
			})
			else nil,
	})
end

return ConversationModal