local Players = game:GetService("Players")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Config = require(ExpChat.Config)
local React = require(parent.React)
local Dictionary = require(parent.llama).Dictionary
local UIBlox = require(parent.UIBlox)
local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)
local ChannelTabDisplayLabel = ExpChatShared.ChannelTabDisplayLabel
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local Interactable = UIBlox.Core.Control.Interactable
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local FFlagExpChatUseSharedChannelTabDisplayLabel = SharedFlags.FFlagExpChatUseSharedChannelTabDisplayLabel
local TextService = game:GetService("TextService")
local Localization = require(ExpChat.Localization)
local getOtherDisplayNameInWhisperChannel = require(ExpChat.getOtherDisplayNameInWhisperChannel)
local getUnreadIndicatorLayout = require(script.Parent.getUnreadIndicatorLayout)
local useTabImpression = require(script.Parent.useTabImpression)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local FFlagExpChatMemoizeChannelBar = require(ExpChat.Flags.FFlagExpChatMemoizeChannelBar)
local unreachable = ExpChatShared.TabTypes.unreachable

local white = Color3.fromRGB(255, 255, 255)

local v = {
	channelName = "",
	hasUnreadMessages = false,
	isDividerVisible = false,
	isTabCollapsed = false,
	isTabSelected = false,
	tabIndex = 1,
	isTabVisibleToUser = true,
	isLayoutReady = true,
	onTabSelected = nil,
	setTransparency = nil,
}

local function createUnreadDot(position: UDim2, backgroundTransparency: number)
	return React.createElement("Frame", {
		Size = UDim2.new(0, 8, 0, 8),
		Position = position,
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Config.ChannelTabsSettings.UnreadDotColor3,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
end

local function ChannelTab(p)
	local joined = Dictionary.join(v, p)
	useTabImpression({
		enabled = joined.isLayoutReady,
		name = joined.channelName,
		tabType = joined.tabType,
		index = joined.tabIndex,
		inOverflow = joined.isTabCollapsed,
		visible = joined.isTabVisibleToUser,
		hasUnreadMessages = joined.hasUnreadMessages,
		isSelected = if FFlagExpChatGlobalTabDefault then joined.isTabSelected else nil,
	})

	local localization = Localization.useLocalization(if FFlagExpChatUseSharedChannelTabDisplayLabel then ChannelTabDisplayLabel.LocalizationKeys else {
		yourServer = "CoreScripts.TextChat.ChannelTabs.Here",
		moreServers = "CoreScripts.TextChat.ChannelTabs.Global2",
		friends = "CoreScripts.TextChat.ChannelTabs.Friends",
		system = "CoreScripts.TextChat.ChannelTabs.System",
		team = "CoreScripts.TextChat.ChannelTabs.Team",
	})

	local tabType = joined.tabType
	local v2 = joined.channelName
	if FFlagExpChatUseSharedChannelTabDisplayLabel then
		v2 = ChannelTabDisplayLabel.getDisplayLabel(
			tabType,
			joined.channelName,
			joined.textChannel,
			Players.LocalPlayer,
			localization
		)
	elseif tabType == "TextChat" then
		local channelName = joined.channelName
		if string.find(channelName, "RBXGeneral") then
			v2 = localization.yourServer
		elseif string.find(channelName, "RBXSystem") then
			v2 = localization.system
		elseif string.find(channelName, "^RBXTeam") then
			v2 = localization.team
		elseif string.find(channelName, "^RBXWhisper") and joined.textChannel and Players.LocalPlayer then
			local otherDisplayNameInWhisperChannel = getOtherDisplayNameInWhisperChannel(
				joined.textChannel,
				Players.LocalPlayer
			)
			if otherDisplayNameInWhisperChannel then
				v2 = otherDisplayNameInWhisperChannel
			end
		end
	elseif tabType == "UniverseChat" then
		if string.find(joined.channelName, "RBXGlobal") then
			v2 = localization.moreServers
		end
	elseif tabType == "FriendsChat" then
		v2 = localization.friends
	else
		unreachable(tabType)
	end

	local text = v2
	local state, setState = React.useState(joined.channelTabsSettings.BackgroundColor3)
	local selectionImageObject = useSelectionCursor(CursorKind.RoundedSlot)
	local v3 = joined.hasUnreadMessages and not joined.isTabCollapsed

	local size
	local position
	local naturalTextWidth, setNaturalTextWidth = React.useBinding(nil)
	local tabWidth, setTabWidth = React.useBinding(nil)
	local function fn(guiObject)
		setTabWidth(guiObject.AbsoluteSize.X)
	end

	React.useEffect(
		function()
			setNaturalTextWidth(nil)
			if not joined.hasUnreadMessages or joined.isTabCollapsed then
				return
			end

			local flag = false
			task.spawn(function()
				local getTextBoundsParams = Instance.new("GetTextBoundsParams")
				getTextBoundsParams.Text = text
				getTextBoundsParams.Font = joined.channelTabsSettings.FontFace
				getTextBoundsParams.Size = joined.channelTabsSettings.TextSize
				getTextBoundsParams.Width = math.huge

				local success, result = pcall(function()
					return TextService:GetTextBoundsAsync(getTextBoundsParams)
				end)
				if success and not flag then
					setNaturalTextWidth(math.ceil(result.X))
				end
			end)

			return function()
				flag = true
			end
		end,
		{
			joined.channelTabsSettings.FontFace,
			joined.channelTabsSettings.TextSize,
			joined.hasUnreadMessages,
			joined.isTabCollapsed,
			text,
		}
	)

	if v3 then
		local mapped = React.joinBindings({
			naturalTextWidth = naturalTextWidth,
			tabWidth = tabWidth,
		}):map(function(value)
			return getUnreadIndicatorLayout(
				joined.hasUnreadMessages,
				joined.isTabCollapsed,
				value.tabWidth,
				value.naturalTextWidth,
				12,
				8,
				8
			)
		end)
		size = mapped:map(function(value): UDim2
			if value then
				return UDim2.new(0, value.textWidth, 1, 0)
			end
			return UDim2.new(1, -40, 1, 0)
		end)
		position = mapped:map(function(value): UDim2
			if value then
				return UDim2.fromOffset(value.textLeft, 0)
			end
			return UDim2.fromOffset(28, 0)
		end)
	end

	local v4 = if FFlagExpChatMemoizeChannelBar
		then React.useCallback(function()
			if joined.onTabSelected then
				joined.onTabSelected(joined.channelName)
			end
		end, { joined.onTabSelected, joined.channelName })
		else joined.onTabSelected

	local ref = if FFlagExpChatMemoizeChannelBar
		then React.useCallback(function(p)
			if joined.tabRef then
				joined.tabRef(p, joined.channelName)
			end
		end, { joined.tabRef, joined.channelName })
		else joined.tabRef

	return React.createElement(Interactable, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = joined.isTabCollapsed and joined.setTransparency(
			joined.channelTabsSettings.BackgroundTransparency
		) or 1,
		BackgroundColor3 = joined.isTabCollapsed and state or joined.channelTabsSettings.BackgroundColor3,
		BorderSizePixel = 0,
		ref = ref,
		SelectionImageObject = selectionImageObject,
		onStateChanged = if FFlagExpChatMemoizeChannelBar then nil else function() end,
		[React.Change.AbsoluteSize] = fn,
		[React.Event.Activated] = v4,
		[React.Event.MouseEnter] = function()
			if joined.isTabCollapsed then
				setState(joined.channelTabsSettings.HoverBackgroundColor3)
			end
		end,
		[React.Event.MouseLeave] = function()
			if joined.isTabCollapsed then
				setState(joined.channelTabsSettings.BackgroundColor3)
			end
		end,
	}, {
		TextLabel = React.createElement("TextLabel", {
			Size = size or UDim2.fromScale(1, 1),
			Position = position,
			BackgroundTransparency = 1,
			Text = text,
			FontFace = joined.channelTabsSettings.FontFace,
			TextSize = joined.channelTabsSettings.TextSize,
			TextColor3 = joined.isTabSelected and joined.channelTabsSettings.SelectedTabTextColor3
				or joined.channelTabsSettings.TextColor3,
			TextTransparency = joined.setTransparency(0),
			TextStrokeColor3 = joined.channelTabsSettings.TextStrokeColor3,
			TextStrokeTransparency = joined.setTransparency(joined.channelTabsSettings.TextStrokeTransparency),
			TextXAlignment = if v3 then Enum.TextXAlignment.Left
				elseif joined.isTabCollapsed then Enum.TextXAlignment.Left
				else Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BorderSizePixel = 0,
		}, {
			UIPadding = if v3
				then nil
				else React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 12 + (joined.isTabCollapsed and 4 or 0)),
					PaddingRight = UDim.new(0, 12),
				}),
			UnreadDot = v3 and createUnreadDot(UDim2.new(0, -8, 0.5, 0), joined.setTransparency(0)),
		}),
		UnreadDot = joined.hasUnreadMessages
			and not v3
			and createUnreadDot(UDim2.new(0, 10, 0.5, 0), joined.setTransparency(0)),
		Highlight = joined.isTabSelected and React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 4),
			Position = UDim2.new(0, 0, 1, -4),
			BackgroundColor3 = white,
			BackgroundTransparency = joined.setTransparency(0),
			BorderSizePixel = 0,
		}),
		Divider = joined.isDividerVisible and React.createElement("Frame", {
			AnchorPoint = joined.isTabCollapsed and Vector2.new(0, 1) or Vector2.new(0, 0.5),
			Position = joined.isTabCollapsed and UDim2.fromScale(0, 1) or UDim2.fromScale(1, 0.5),
			Size = joined.isTabCollapsed and UDim2.new(1, 0, 0, Config.ChannelTabsSettings.DividerSize)
				or UDim2.new(0, Config.ChannelTabsSettings.DividerSize, 0.8, 0),
			BackgroundTransparency = joined.setTransparency(Config.ChannelTabsSettings.DividerTransparency),
			BackgroundColor3 = Config.ChannelTabsSettings.DividerColor3,
			BorderSizePixel = 0,
		}),
	})
end

return if FFlagExpChatMemoizeChannelBar then React.memo(ChannelTab) else ChannelTab